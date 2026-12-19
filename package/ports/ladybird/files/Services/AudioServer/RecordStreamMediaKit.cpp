/*
 * Copyright (c) 2026, Sente
 *
 * SPDX-License-Identifier: BSD-2-Clause
 */

#include <AK/Vector.h>
#include <AudioServer/PlatformAudio.h>

#include <MediaDefs.h>
#include <MediaRecorder.h>
#include <MediaRoster.h>
#include <TimeSource.h>

// Microphones as Haiku's Media Kit has them: every source of raw audio that is a device.

namespace Audio {

namespace {

constexpr auto DEVICE_ID_PREFIX = "media-kit:"sv;
constexpr i32 MOST_NODES = 32;

media_format raw_audio()
{
    media_format format {};
    format.type = B_MEDIA_RAW_AUDIO;
    format.u.raw_audio = media_raw_audio_format::wildcard;
    return format;
}

Vector<live_node_info> live_microphones()
{
    auto format = raw_audio();
    Vector<live_node_info> found;
    found.resize(MOST_NODES);
    int32 count = MOST_NODES;
    if (BMediaRoster::Roster()->GetLiveNodes(found.data(), &count, nullptr, &format, nullptr, B_BUFFER_PRODUCER | B_PHYSICAL_INPUT) != B_OK)
        count = 0;
    found.shrink(min(count, MOST_NODES));
    return found;
}

template<typename Sample>
float as_float(Sample sample)
{
    if constexpr (IsSame<Sample, float>)
        return sample;
    else if constexpr (IsSame<Sample, u8>)
        return (static_cast<float>(sample) - 128.f) / 128.f;
    else
        return static_cast<float>(sample) / -static_cast<float>(NumericLimits<Sample>::min());
}

class RecordStreamMediaKit final : public RecordStream {
public:
    explicit RecordStreamMediaKit(RecordCallback callback)
        : m_callback(move(callback))
        , m_recorder("Flit microphone", B_MEDIA_RAW_AUDIO)
    {
    }

    virtual ~RecordStreamMediaKit() override
    {
        auto* roster = BMediaRoster::Roster();
        if (m_recorder.IsConnected()) {
            m_recorder.Stop(true);
            m_recorder.Disconnect();
        }
        if (roster && m_microphone != media_node::null)
            roster->ReleaseNode(m_microphone);
    }

    virtual SampleSpecification const& sample_specification() const override { return m_specification; }

    ErrorOr<void> open(ByteString const& name)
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

        media_output output;
        int32 count = 0;
        TRY(check(roster->GetFreeOutputsFor(m_microphone, &output, 1, &count, B_MEDIA_RAW_AUDIO)));
        if (count < 1)
            return Error::from_string_literal("The microphone is in use");
        m_recorder.SetHooks(record, nullptr, this);
        TRY(check(m_recorder.Connect(m_microphone, &output, &output.format)));

        auto const& format = m_recorder.Format().u.raw_audio;
        if (format.frame_rate < 1 || format.channel_count < 1)
            return Error::from_string_literal("The microphone's format is not known");
        m_specification = { static_cast<u32>(format.frame_rate + 0.5f), format.channel_count == 1 ? ChannelMap::mono() : ChannelMap::stereo() };

        TRY(check(m_recorder.Start()));
        // Haiku's recorder starts a sound card's clock alone, and the card sends nothing until it is started too.
        if (auto* clock = roster->MakeTimeSourceFor(m_microphone)) {
            roster->StartNode(m_microphone, clock->Now());
            clock->Release();
        }
        return {};
    }

private:
    status_t find(ByteString const& name)
    {
        auto* roster = BMediaRoster::Roster();
        if (name.is_empty())
            return roster->GetAudioInput(&m_microphone);
        for (auto const& microphone : live_microphones()) {
            if (name == microphone.name)
                return roster->GetNodeFor(microphone.node.node, &m_microphone);
        }
        return B_NAME_NOT_FOUND;
    }

    static void record(void* cookie, bigtime_t, void* data, size_t size, media_format const& format)
    {
        auto& stream = *static_cast<RecordStreamMediaKit*>(cookie);
        switch (format.u.raw_audio.format) {
        case media_raw_audio_format::B_AUDIO_FLOAT:
            return stream.deliver<float>(data, size, format.u.raw_audio);
        case media_raw_audio_format::B_AUDIO_INT:
            return stream.deliver<i32>(data, size, format.u.raw_audio);
        case media_raw_audio_format::B_AUDIO_SHORT:
            return stream.deliver<i16>(data, size, format.u.raw_audio);
        case media_raw_audio_format::B_AUDIO_CHAR:
            return stream.deliver<i8>(data, size, format.u.raw_audio);
        case media_raw_audio_format::B_AUDIO_UCHAR:
            return stream.deliver<u8>(data, size, format.u.raw_audio);
        }
    }

    // Of more than two channels, the first two are heard.
    template<typename Sample>
    void deliver(void const* data, size_t size, media_raw_audio_format const& format)
    {
        size_t const channels = format.channel_count;
        size_t const heard = m_specification.channel_count();
        if (channels < heard || channels == 0)
            return;
        ReadonlySpan<Sample> samples { static_cast<Sample const*>(data), size / sizeof(Sample) };
        size_t const frames = samples.size() / channels;
        m_samples.resize(frames * heard);
        for (size_t frame = 0; frame < frames; ++frame) {
            for (size_t channel = 0; channel < heard; ++channel)
                m_samples[frame * heard + channel] = as_float(samples[frame * channels + channel]);
        }
        auto lasted = AK::Duration::from_time_units(static_cast<i64>(frames), 1, m_specification.sample_rate());
        m_callback(ReadonlySpan<float> { m_samples.span() }.reinterpret<u8 const>(), m_specification, MonotonicTime::now() - lasted);
    }

    RecordCallback m_callback;
    media_node m_microphone;
    BMediaRecorder m_recorder;
    SampleSpecification m_specification;
    Vector<float> m_samples;
};

}

// FIXME: The stream has the device's own format, whatever is asked for.
NonnullRefPtr<RecordStream::CreatePromise> create_platform_record_stream(SampleSpecification const&, u32, StringView device_id, RecordStream::RecordCallback callback)
{
    auto promise = RecordStream::CreatePromise::construct();
    ByteString name;
    if (device_id.starts_with(DEVICE_ID_PREFIX))
        name = device_id.substring_view(DEVICE_ID_PREFIX.length());
    auto stream = adopt_ref(*new RecordStreamMediaKit(move(callback)));
    if (auto opened = stream->open(name); opened.is_error()) {
        warnln("No microphone: {}", opened.error());
        promise->reject(opened.release_error());
    } else {
        promise->resolve(stream);
    }
    return promise;
}

// FIXME: A microphone plugged in later is not told of.
void watch_platform_audio_devices(AudioDeviceListCallback on_device_list)
{
    AudioDeviceEnumeration devices;
    if (auto* roster = BMediaRoster::Roster()) {
        // Haiku's mixer is all that plays sound: which card it plays on is the system's to choose.
        devices.outputs.append({ .dom_device_id = "media-kit:mixer", .label = "System", .group_id = {}, .sample_rate_hz = 0, .channel_count = 2, .is_default = true });
        media_node default_input;
        bool const has_default = roster->GetAudioInput(&default_input) == B_OK;
        for (auto const& microphone : live_microphones()) {
            ByteString name { microphone.name };
            devices.inputs.append({
                .dom_device_id = ByteString::formatted("{}{}", DEVICE_ID_PREFIX, name),
                .label = name,
                .group_id = {},
                .sample_rate_hz = 0,
                .channel_count = 0,
                .is_default = has_default && microphone.node.node == default_input.node,
            });
        }
        if (has_default)
            roster->ReleaseNode(default_input);
    }
    on_device_list(move(devices));
}

}
