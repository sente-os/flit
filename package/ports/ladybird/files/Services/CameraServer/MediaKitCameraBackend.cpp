/*
 * Copyright (c) 2026, Sente
 *
 * SPDX-License-Identifier: BSD-2-Clause
 */

#include <AK/AnyOf.h>
#include <AK/HashTable.h>
#include <CameraServer/CameraBackend.h>
#include <LibCore/EventLoop.h>

#include <GraphicsDefs.h>
#include <Looper.h>
#include <MediaAddOn.h>
#include <MediaDefs.h>
#include <MediaRecorder.h>
#include <MediaRoster.h>
#include <Messenger.h>
#include <TimeSource.h>

#include <atomic>

// The cameras as Haiku's Media Kit has them: every source of raw video that is a device.

namespace CameraServer {

namespace {

constexpr auto DEVICE_ID_PREFIX = "media-kit:"sv;
constexpr i32 MOST_NODES = 32;

// How long a camera has for its first picture, each time it is started. The last times are for one that is slow.
constexpr bigtime_t FIRST_PICTURE_TIMEOUTS[] = { 4'000'000, 4'000'000, 4'000'000, 6'000'000, 8'000'000, 10'000'000 };

media_format wanted_format(u32 width, u32 height)
{
    media_format format {};
    format.type = B_MEDIA_RAW_VIDEO;
    format.u.raw_video = media_raw_video_format::wildcard;
    format.u.raw_video.display.format = B_RGB32;
    format.u.raw_video.display.line_width = width;
    format.u.raw_video.display.line_count = height;
    return format;
}

// The default camera, which is in use as long as this is.
class Node {
    AK_MAKE_NONCOPYABLE(Node);

public:
    Node() = default;
    ~Node()
    {
        if (node != media_node::null)
            BMediaRoster::Roster()->ReleaseNode(node);
    }

    media_node node;
};

ByteString default_camera_name()
{
    Node camera;
    live_node_info info;
    auto* roster = BMediaRoster::Roster();
    if (roster->GetVideoInput(&camera.node) != B_OK || roster->GetLiveNodeInfo(camera.node, &info) != B_OK)
        return {};
    return info.name;
}

Vector<dormant_node_info> dormant_cameras()
{
    auto format = wanted_format(0, 0);
    Vector<dormant_node_info> found;
    found.resize(MOST_NODES);
    int32 count = MOST_NODES;
    if (BMediaRoster::Roster()->GetDormantNodes(found.data(), &count, nullptr, &format, nullptr, B_BUFFER_PRODUCER | B_PHYSICAL_INPUT) != B_OK)
        count = 0;
    found.shrink(min(count, MOST_NODES));
    return found;
}

Vector<Camera::DeviceInfo> cameras()
{
    Vector<Camera::DeviceInfo> devices;
    if (!BMediaRoster::Roster())
        return devices;
    auto default_name = default_camera_name();
    HashTable<ByteString> names;
    for (auto const& camera : dormant_cameras()) {
        ByteString name { camera.name };
        if (names.set(name) != HashSetResult::InsertedNewEntry)
            continue;
        devices.append({
            .dom_device_id = ByteString::formatted("{}{}", DEVICE_ID_PREFIX, name),
            .label = name,
            .group_id = {},
            .is_default = name == default_name,
        });
    }
    // Haiku chooses its default camera as it starts, so one plugged in later is nobody's choice.
    if (!devices.is_empty() && !any_of(devices, [](auto const& device) { return device.is_default; }))
        devices.first().is_default = true;
    return devices;
}

// Hears from the media server that a device came or went.
class Watcher final : public BLooper {
public:
    explicit Watcher(Function<void()> on_change)
        : BLooper("camera watcher")
        , m_on_change(move(on_change))
    {
    }

    virtual void MessageReceived(BMessage* message) override
    {
        if (message->what == B_MEDIA_FLAVORS_CHANGED)
            m_on_change();
        else
            BLooper::MessageReceived(message);
    }

private:
    Function<void()> m_on_change;
};

class MediaKitStream final : public CameraStream {
public:
    explicit MediaKitStream(NonnullRefPtr<CameraStreamListener> listener)
        : m_listener(move(listener))
        , m_recorder("Flit camera", B_MEDIA_RAW_VIDEO)
    {
    }

    virtual ~MediaKitStream() override
    {
        if (m_stop >= B_OK)
            delete_sem(m_stop);
        if (m_starter >= B_OK) {
            status_t result;
            wait_for_thread(m_starter, &result);
        }
        if (m_recorder.IsConnected()) {
            auto* roster = BMediaRoster::Roster();
            m_recorder.Stop(true);
            roster->StopNode(m_camera.node, 0, true);
            m_recorder.Disconnect();
        }
    }

    ErrorOr<void> open(ByteString const& name, Camera::StreamRequest request)
    {
        auto check = [](status_t status) -> ErrorOr<void> {
            if (status != B_OK)
                return Error::from_errno(status);
            return {};
        };
        auto* roster = BMediaRoster::Roster();
        if (!roster)
            return Error::from_string_literal("The media server does not answer");
        TRY(check(m_recorder.InitCheck()));
        TRY(check(find(name)));

        m_recorder.SetHooks(record, nullptr, this);
        // A camera that has no such size may refuse it, rather than give the nearest.
        auto connected = connect(wanted_format(request.width, request.height));
        if (connected != B_OK)
            connected = connect(wanted_format(0, 0));
        TRY(check(connected));

        auto const& format = m_recorder.Format().u.raw_video;
        m_width = format.display.line_width;
        m_height = format.display.line_count;
        m_bytes_per_row = format.display.bytes_per_row;
        if (m_bytes_per_row == 0)
            m_bytes_per_row = static_cast<size_t>(m_width) * 4;
        if (format.display.format != B_RGB32 || m_width == 0 || m_height == 0 || m_bytes_per_row < static_cast<size_t>(m_width) * 4)
            return Error::from_string_literal("The camera's format is not known");
        m_listener->format_decided(m_width, m_height, format.field_rate >= 1 ? static_cast<u32>(format.field_rate + 0.5f) : DEFAULT_FRAME_RATE);

        TRY(check(m_recorder.Start()));
        start_camera();

        m_stop = create_sem(0, "camera closes");
        TRY(check(min(m_stop, B_OK)));
        m_starter = spawn_thread(see_to_first_picture, "camera starter", B_NORMAL_PRIORITY, this);
        TRY(check(min(m_starter, B_OK)));
        return check(resume_thread(m_starter));
    }

private:
    void start_camera()
    {
        // It starts at the time told by its own clock, which a recorder of Haiku's takes for the system's.
        auto* roster = BMediaRoster::Roster();
        if (auto* clock = roster->MakeTimeSourceFor(m_camera.node)) {
            roster->StartNode(m_camera.node, clock->Now());
            clock->Release();
        }
    }

    // Haiku's camera node tells nobody that its USB stream did not start, as when the system has no memory to spare for
    // one: it counts as running, and gives no picture. Stopped and started again, it asks for that memory again.
    static status_t see_to_first_picture(void* cookie)
    {
        auto& stream = *static_cast<MediaKitStream*>(cookie);
        bool is_first = true;
        for (auto timeout : FIRST_PICTURE_TIMEOUTS) {
            if (!is_first) {
                warnln("CameraServer: the camera gives no picture, so it is started again");
                BMediaRoster::Roster()->StopNode(stream.m_camera.node, 0, true);
                stream.start_camera();
            }
            is_first = false;
            if (acquire_sem_etc(stream.m_stop, 1, B_RELATIVE_TIMEOUT, timeout) != B_TIMED_OUT || stream.m_has_picture)
                return B_OK;
        }
        warnln("CameraServer: the camera gives no picture");
        stream.m_listener->ended();
        return B_OK;
    }

    status_t find(ByteString const& name)
    {
        auto* roster = BMediaRoster::Roster();
        if (name.is_empty() && roster->GetVideoInput(&m_camera.node) == B_OK)
            return B_OK;
        for (auto const& camera : dormant_cameras()) {
            if (!name.is_empty() && name != camera.name)
                continue;
            // A camera can be had once only, so one that a program uses already is shared.
            live_node_info live;
            int32 count = 1;
            if (roster->GetLiveNodes(&live, &count, nullptr, nullptr, camera.name, B_PHYSICAL_INPUT) == B_OK && count > 0)
                return roster->GetNodeFor(live.node.node, &m_camera.node);
            return roster->InstantiateDormantNode(camera, &m_camera.node, B_FLAVOR_IS_GLOBAL);
        }
        return B_NAME_NOT_FOUND;
    }

    status_t connect(media_format const& format)
    {
        media_output output;
        int32 count = 0;
        auto status = BMediaRoster::Roster()->GetFreeOutputsFor(m_camera.node, &output, 1, &count, B_MEDIA_RAW_VIDEO);
        if (status == B_OK && count < 1)
            status = B_MEDIA_BAD_SOURCE;
        return status == B_OK ? m_recorder.Connect(m_camera.node, &output, &format) : status;
    }

    static void record(void* cookie, bigtime_t, void* data, size_t size, media_format const&)
    {
        auto& stream = *static_cast<MediaKitStream*>(cookie);
        if (size < stream.m_bytes_per_row * stream.m_height)
            return;
        stream.m_has_picture = true;
        stream.m_listener->frame_arrived({
            .format = PixelFormat::BGRA,
            .width = stream.m_width,
            .height = stream.m_height,
            .data = { static_cast<u8 const*>(data), size },
            .bytes_per_row = stream.m_bytes_per_row,
            .captured_at = MonotonicTime::now(),
        });
    }

    NonnullRefPtr<CameraStreamListener> m_listener;
    Node m_camera;
    BMediaRecorder m_recorder;
    u32 m_width { 0 };
    u32 m_height { 0 };
    size_t m_bytes_per_row { 0 };
    std::atomic<bool> m_has_picture { false };
    // Nothing releases it: that it is deleted is what the starter waits for.
    sem_id m_stop { -1 };
    thread_id m_starter { -1 };
};

class MediaKitCameras final : public CameraBackend {
public:
    virtual ~MediaKitCameras() override
    {
        if (m_watcher && m_watcher->Lock())
            m_watcher->Quit();
    }

    virtual void watch_devices(Function<void(Vector<Camera::DeviceInfo>)> on_device_list) override
    {
        m_on_device_list = move(on_device_list);
        m_on_device_list(cameras());
        auto* roster = BMediaRoster::Roster();
        if (!roster)
            return;
        auto& event_loop = Core::EventLoop::current();
        m_watcher = new Watcher([this, &event_loop] {
            event_loop.deferred_invoke([this] { m_on_device_list(cameras()); });
        });
        m_watcher->Run();
        roster->StartWatching(BMessenger(m_watcher), B_MEDIA_FLAVORS_CHANGED);
    }

    virtual ErrorOr<NonnullOwnPtr<CameraStream>> open(ByteString const& device_id, Camera::StreamRequest request, NonnullRefPtr<CameraStreamListener> listener) override
    {
        ByteString name;
        if (!device_id.is_empty()) {
            if (!device_id.starts_with(DEVICE_ID_PREFIX))
                return Error::from_string_literal("No such camera");
            name = device_id.substring(DEVICE_ID_PREFIX.length());
        }
        auto stream = make<MediaKitStream>(move(listener));
        TRY(stream->open(name, request));
        return stream;
    }

private:
    Function<void(Vector<Camera::DeviceInfo>)> m_on_device_list;
    // The watcher deletes itself once it is told to quit.
    Watcher* m_watcher { nullptr };
};

}

NonnullOwnPtr<CameraBackend> create_platform_camera_backend()
{
    return make<MediaKitCameras>();
}

}
