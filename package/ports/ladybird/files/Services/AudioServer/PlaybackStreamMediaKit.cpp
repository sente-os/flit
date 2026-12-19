/*
 * Copyright (c) 2026, Sente
 *
 * SPDX-License-Identifier: BSD-2-Clause
 */

#include <AK/Atomic.h>
#include <AK/ConditionVariable.h>
#include <AK/Mutex.h>
#include <AK/Queue.h>
#include <AK/Time.h>
#include <AudioServer/PlatformAudio.h>
#include <LibCore/EventLoop.h>
#include <LibCore/Promise.h>
#include <LibCore/ThreadedPromise.h>
#include <LibThreading/Thread.h>

#include <MediaDefs.h>
#include <SoundPlayer.h>

#include <memory>

namespace Audio {

namespace {

// Plays through the system's mixer. Its player is made, started, stopped and deleted on a thread of the stream's own,
// as each of these waits for the media server.
class PlaybackStreamMediaKit final : public PlaybackStream {
public:
    // Shared by the stream, its control thread and the player, which calls back on a thread of the Media Kit's.
    struct State : public AtomicRefCounted<State> {
        explicit State(AudioDataRequestCallback callback)
            : data_request_callback(move(callback))
        {
        }

        ErrorOr<void> open(u32 target_latency_ms);
        ErrorOr<void> start();
        void wait_until_played();
        void stop();
        void run();
        bool enqueue(Function<void()>);
        void exit();

        static void fill(void* cookie, void* buffer, size_t size, media_raw_audio_format const&);

        AudioDataRequestCallback data_request_callback;
        std::unique_ptr<BSoundPlayer> player;
        SampleSpecification specification;
        AK::Duration buffer_duration;
        bool is_started { false };

        Atomic<i64> latency_us { 0 };
        Atomic<float> volume { 1 };
        // While the last of the sound plays, no more is asked for.
        Atomic<bool> is_draining { false };

        Mutex mutex;
        ConditionVariable wake_condition { mutex };
        Queue<Function<void()>> tasks;
        bool should_exit { false };
    };

    static NonnullRefPtr<CreatePromise> create(OutputState, u32 target_latency_ms, AudioDataRequestCallback);

    explicit PlaybackStreamMediaKit(NonnullRefPtr<State> state)
        : m_state(move(state))
    {
    }

    virtual ~PlaybackStreamMediaKit() override { m_state->exit(); }

    virtual SampleSpecification sample_specification() const override { return m_state->specification; }
    virtual StringView name() const override { return "Media Kit"sv; }

    virtual NonnullRefPtr<Core::ThreadedPromise<void>> resume() override;
    virtual NonnullRefPtr<Core::ThreadedPromise<void>> drain_buffer_and_suspend() override;
    virtual NonnullRefPtr<Core::ThreadedPromise<void>> discard_buffer_and_suspend() override;

    // The player goes on asking while there is nothing to play, and plays silence.
    virtual void notify_data_available() override { }

    virtual NonnullRefPtr<Core::ThreadedPromise<void>> set_volume(double) override;

    // FIXME: Tell when the media server is restarted, after which the player is silent.
    virtual void set_on_output_lost(Function<void()>) override { }

private:
    NonnullRefPtr<Core::ThreadedPromise<void>> perform(Function<ErrorOr<void>(State&)>);

    NonnullRefPtr<State> m_state;
};

void PlaybackStreamMediaKit::State::fill(void* cookie, void* buffer, size_t size, media_raw_audio_format const&)
{
    auto& state = *static_cast<State*>(cookie);
    Span<float> samples { static_cast<float*>(buffer), size / sizeof(float) };

    size_t written = 0;
    if (!state.is_draining) {
        auto starts_playing_at = MonotonicTime::now() + AK::Duration::from_microseconds(state.latency_us);
        auto data = state.data_request_callback(samples, starts_playing_at);
        written = min(data.size(), samples.size());
        if (written > 0 && data.data() != samples.data())
            memmove(samples.data(), data.data(), written * sizeof(float));
    }

    if (auto volume = state.volume.load(); volume != 1) {
        for (auto& sample : samples.trim(written))
            sample *= volume;
    }
    samples.slice(written).fill(0);
}

ErrorOr<void> PlaybackStreamMediaKit::State::open(u32 target_latency_ms)
{
    // The mixer's own rate saves it from converting. Whatever its device, it takes two channels.
    media_raw_audio_format format = media_raw_audio_format::wildcard;
    format.channel_count = 2;
    format.format = media_raw_audio_format::B_AUDIO_FLOAT;
    format.byte_order = B_MEDIA_HOST_ENDIAN;

    auto connect = [&]() -> ErrorOr<media_raw_audio_format> {
        player = std::make_unique<BSoundPlayer>(&format, "Flit", fill, nullptr, this);
        if (auto status = player->InitCheck(); status != B_OK)
            return Error::from_errno(status);
        return player->Format();
    };

    auto given = TRY(connect());
    auto const frame_size = given.channel_count * sizeof(float);
    auto const wanted_size = static_cast<size_t>(given.frame_rate * target_latency_ms / 1000) * frame_size;
    if (given.buffer_size > wanted_size) {
        format.frame_rate = given.frame_rate;
        format.buffer_size = wanted_size;
        given = TRY(connect());
    }

    if (given.format != media_raw_audio_format::B_AUDIO_FLOAT || given.channel_count != 2 || given.frame_rate <= 0)
        return Error::from_string_literal("The system's mixer refused the format");

    specification = { static_cast<u32>(given.frame_rate + 0.5f), ChannelMap::stereo() };
    buffer_duration = AK::Duration::from_time_units(given.buffer_size / frame_size, 1, specification.sample_rate());
    return {};
}

ErrorOr<void> PlaybackStreamMediaKit::State::start()
{
    is_draining = false;
    if (is_started)
        return {};
    latency_us = player->Latency();
    if (auto status = player->Start(); status != B_OK)
        return Error::from_errno(status);
    is_started = true;
    return {};
}

void PlaybackStreamMediaKit::State::wait_until_played()
{
    if (!is_started)
        return;
    is_draining = true;
    snooze(player->Latency() + buffer_duration.to_microseconds());
}

void PlaybackStreamMediaKit::State::stop()
{
    if (!is_started)
        return;
    player->Stop();
    is_started = false;
}

void PlaybackStreamMediaKit::State::run()
{
    while (true) {
        Function<void()> task;
        {
            MutexLocker locker { mutex };
            while (tasks.is_empty() && !should_exit)
                wake_condition.wait();
            if (tasks.is_empty())
                break;
            task = tasks.dequeue();
        }
        task();
    }
    stop();
    player = nullptr;
}

bool PlaybackStreamMediaKit::State::enqueue(Function<void()> task)
{
    MutexLocker locker { mutex };
    if (should_exit)
        return false;
    tasks.enqueue(move(task));
    wake_condition.signal();
    return true;
}

void PlaybackStreamMediaKit::State::exit()
{
    MutexLocker locker { mutex };
    should_exit = true;
    wake_condition.signal();
}

NonnullRefPtr<PlaybackStream::CreatePromise> PlaybackStreamMediaKit::create(OutputState initial_state, u32 target_latency_ms, AudioDataRequestCallback callback)
{
    auto promise = CreatePromise::construct();
    auto state = make_ref_counted<State>(move(callback));
    auto& event_loop = Core::EventLoop::current();

    auto thread = Threading::Thread::try_create("Audio Control"sv, [=, &event_loop]() mutable -> intptr_t {
        auto opened = state->open(target_latency_ms);
        if (!opened.is_error() && initial_state == OutputState::Playing)
            opened = state->start();
        if (opened.is_error()) {
            warnln("No sound: {}", opened.error());
            state->player = nullptr;
            event_loop.deferred_invoke([promise = move(promise), error = opened.release_error()] mutable {
                promise->reject(move(error));
            });
            return 1;
        }
        event_loop.deferred_invoke([promise = move(promise), state] mutable {
            promise->resolve(adopt_ref(*new PlaybackStreamMediaKit(move(state))));
        });
        state->run();
        return 0;
    });
    if (thread.is_error()) {
        promise->reject(thread.release_error());
        return promise;
    }
    thread.value()->start();
    thread.value()->detach();
    return promise;
}

NonnullRefPtr<Core::ThreadedPromise<void>> PlaybackStreamMediaKit::perform(Function<ErrorOr<void>(State&)> task)
{
    auto promise = Core::ThreadedPromise<void>::create();
    bool is_enqueued = m_state->enqueue([&state = *m_state, promise, task = move(task)] {
        if (auto result = task(state); result.is_error())
            promise->reject(result.release_error());
        else
            promise->resolve();
    });
    if (!is_enqueued)
        promise->reject(Error::from_string_literal("The stream is closed"));
    return promise;
}

NonnullRefPtr<Core::ThreadedPromise<void>> PlaybackStreamMediaKit::resume()
{
    return perform([](State& state) { return state.start(); });
}

NonnullRefPtr<Core::ThreadedPromise<void>> PlaybackStreamMediaKit::drain_buffer_and_suspend()
{
    return perform([](State& state) -> ErrorOr<void> {
        state.wait_until_played();
        state.stop();
        return {};
    });
}

NonnullRefPtr<Core::ThreadedPromise<void>> PlaybackStreamMediaKit::discard_buffer_and_suspend()
{
    return perform([](State& state) -> ErrorOr<void> {
        state.stop();
        return {};
    });
}

NonnullRefPtr<Core::ThreadedPromise<void>> PlaybackStreamMediaKit::set_volume(double volume)
{
    m_state->volume = static_cast<float>(clamp(volume, 0.0, 1.0));
    auto promise = Core::ThreadedPromise<void>::create();
    promise->resolve();
    return promise;
}

}

NonnullRefPtr<PlaybackStream::CreatePromise> create_platform_playback_stream(OutputState initial_state, u32 target_latency_ms, PlaybackStream::AudioDataRequestCallback callback)
{
    return PlaybackStreamMediaKit::create(initial_state, target_latency_ms, move(callback));
}

}
