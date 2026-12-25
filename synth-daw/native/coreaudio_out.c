// native/coreaudio_out.c
// Low-latency macOS CoreAudio AudioQueue stereo f32 PCM output shim for synth-daw.
// Lock-free SPSC ring buffer, zero child processes, smooth anti-click fade-out on pause/stop.

#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdatomic.h>

#ifdef __APPLE__
#include <AudioToolbox/AudioToolbox.h>

#define RING_CAP_FLOATS 65536u /* 32,768 stereo frames (~682 ms at 48 kHz), power of 2 */
#define RING_MASK (RING_CAP_FLOATS - 1u)
#define NUM_BUFFERS 3
#define BUFFER_FRAMES 512u     /* ~10.67 ms per CoreAudio buffer at 48 kHz */
#define BUFFER_FLOATS (BUFFER_FRAMES * 2u)

typedef struct {
    AudioQueueRef queue;
    AudioQueueBufferRef buffers[NUM_BUFFERS];
    float ring[RING_CAP_FLOATS];
    _Atomic uint32_t read_idx;
    _Atomic uint32_t write_idx;
    _Atomic uint32_t drop_until;
    _Atomic uint32_t has_drop;
    _Atomic uint32_t stopping;
    float last_l;
    float last_r;
} SynthAudioState;

static SynthAudioState *g_audio = NULL;

static float sanitize_sample(float x) {
    if (x >= -1.0f && x <= 1.0f) {
        return x;
    }
    if (x > 1.0f) return 1.0f;
    if (x < -1.0f) return -1.0f;
    return 0.0f;
}

static void audio_queue_cb(void *user_data, AudioQueueRef aq, AudioQueueBufferRef buf) {
    SynthAudioState *st = (SynthAudioState *)user_data;
    if (!st || !buf) return;

    float *dst = (float *)buf->mAudioData;
    uint32_t total = BUFFER_FLOATS;

    if (atomic_load_explicit(&st->stopping, memory_order_acquire)) {
        memset(dst, 0, total * sizeof(float));
        buf->mAudioDataByteSize = total * sizeof(float);
        return;
    }

    uint32_t r = atomic_load_explicit(&st->read_idx, memory_order_relaxed);
    uint32_t w = atomic_load_explicit(&st->write_idx, memory_order_acquire);

    if (atomic_load_explicit(&st->has_drop, memory_order_acquire)) {
        uint32_t target = atomic_load_explicit(&st->drop_until, memory_order_acquire);
        if ((int32_t)(target - r) > 0) {
            r = target;
            atomic_store_explicit(&st->read_idx, r, memory_order_release);
        }
        if (r == target) {
            atomic_store_explicit(&st->has_drop, 0u, memory_order_release);
        }
    }

    uint32_t avail = w - r;
    avail &= ~1u; /* Keep stereo L/R frame alignment */

    uint32_t to_copy = avail < total ? avail : total;
    for (uint32_t i = 0; i < to_copy; i++) {
        dst[i] = sanitize_sample(st->ring[(r + i) & RING_MASK]);
    }
    if (to_copy >= 2u) {
        st->last_l = dst[to_copy - 2u];
        st->last_r = dst[to_copy - 1u];
    }
    if (to_copy > 0u) {
        atomic_store_explicit(&st->read_idx, r + to_copy, memory_order_release);
    }

    /* Smooth exponential decay to silence on pause/underrun to prevent speaker clicks */
    float l = st->last_l;
    float r_ch = st->last_r;
    for (uint32_t i = to_copy; i + 1u < total; i += 2u) {
        l *= 0.90f;
        r_ch *= 0.90f;
        if (l > -1e-5f && l < 1e-5f) l = 0.0f;
        if (r_ch > -1e-5f && r_ch < 1e-5f) r_ch = 0.0f;
        dst[i] = l;
        dst[i + 1u] = r_ch;
    }
    st->last_l = l;
    st->last_r = r_ch;

    buf->mAudioDataByteSize = total * sizeof(float);
    AudioQueueEnqueueBuffer(aq, buf, 0, NULL);
}

int32_t synth_audio_open(uint32_t sample_rate) {
    if (g_audio != NULL) return 0;
    if (sample_rate < 8000u || sample_rate > 192000u) return -1;

    SynthAudioState *st = (SynthAudioState *)calloc(1, sizeof(SynthAudioState));
    if (!st) return -2;

    atomic_init(&st->read_idx, 0u);
    atomic_init(&st->write_idx, 0u);
    atomic_init(&st->drop_until, 0u);
    atomic_init(&st->has_drop, 0u);
    atomic_init(&st->stopping, 0u);

    AudioStreamBasicDescription fmt;
    memset(&fmt, 0, sizeof(fmt));
    fmt.mSampleRate = (Float64)sample_rate;
    fmt.mFormatID = kAudioFormatLinearPCM;
    fmt.mFormatFlags = kLinearPCMFormatFlagIsFloat | kLinearPCMFormatFlagIsPacked;
    fmt.mBitsPerChannel = 32;
    fmt.mChannelsPerFrame = 2;
    fmt.mFramesPerPacket = 1;
    fmt.mBytesPerFrame = 8;
    fmt.mBytesPerPacket = 8;

    OSStatus err = AudioQueueNewOutput(&fmt, audio_queue_cb, st, NULL, NULL, 0, &st->queue);
    if (err != noErr || !st->queue) {
        free(st);
        return (int32_t)err;
    }

    uint32_t buf_bytes = BUFFER_FLOATS * (uint32_t)sizeof(float);
    for (int i = 0; i < NUM_BUFFERS; i++) {
        err = AudioQueueAllocateBuffer(st->queue, buf_bytes, &st->buffers[i]);
        if (err != noErr || !st->buffers[i]) {
            AudioQueueDispose(st->queue, true);
            free(st);
            return (int32_t)err;
        }
        memset(st->buffers[i]->mAudioData, 0, buf_bytes);
        st->buffers[i]->mAudioDataByteSize = buf_bytes;
        AudioQueueEnqueueBuffer(st->queue, st->buffers[i], 0, NULL);
    }

    (void)AudioQueueSetParameter(st->queue, kAudioQueueParam_Volume, 1.0f);

    err = AudioQueueStart(st->queue, NULL);
    if (err != noErr) {
        AudioQueueDispose(st->queue, true);
        free(st);
        return (int32_t)err;
    }

    g_audio = st;
    return 0;
}

uint32_t synth_audio_write(const float *samples, size_t sample_count) {
    SynthAudioState *st = g_audio;
    if (!st || !samples || sample_count == 0) return 0u;
    if (atomic_load_explicit(&st->stopping, memory_order_acquire)) return 0u;

    uint32_t w = atomic_load_explicit(&st->write_idx, memory_order_relaxed);
    uint32_t r = atomic_load_explicit(&st->read_idx, memory_order_acquire);
    uint32_t used = w - r;
    if (used >= RING_CAP_FLOATS) return 0u;

    uint32_t free_slots = (RING_CAP_FLOATS - used) & ~1u;
    uint32_t want = (uint32_t)(sample_count & ~(size_t)1u);
    uint32_t n = want < free_slots ? want : free_slots;

    for (uint32_t i = 0; i < n; i++) {
        st->ring[(w + i) & RING_MASK] = samples[i];
    }
    atomic_store_explicit(&st->write_idx, w + n, memory_order_release);
    return n;
}

uint32_t synth_audio_queued_samples(void) {
    SynthAudioState *st = g_audio;
    if (!st) return 0u;
    uint32_t w = atomic_load_explicit(&st->write_idx, memory_order_acquire);
    uint32_t r = atomic_load_explicit(&st->read_idx, memory_order_acquire);
    if (atomic_load_explicit(&st->has_drop, memory_order_acquire)) {
        uint32_t target = atomic_load_explicit(&st->drop_until, memory_order_acquire);
        if ((int32_t)(target - r) > 0) {
            r = target;
        }
    }
    return w - r;
}

void synth_audio_clear(void) {
    SynthAudioState *st = g_audio;
    if (!st) return;
    uint32_t w = atomic_load_explicit(&st->write_idx, memory_order_acquire);
    atomic_store_explicit(&st->drop_until, w, memory_order_release);
    atomic_store_explicit(&st->has_drop, 1u, memory_order_release);
}

void synth_audio_close(void) {
    SynthAudioState *st = g_audio;
    if (!st) return;
    g_audio = NULL;
    atomic_store_explicit(&st->stopping, 1u, memory_order_release);
    if (st->queue) {
        AudioQueueStop(st->queue, true);
        AudioQueueDispose(st->queue, true);
        st->queue = NULL;
    }
    free(st);
}

#else

int32_t synth_audio_open(uint32_t sample_rate) {
    (void)sample_rate;
    return -1;
}

uint32_t synth_audio_write(const float *samples, size_t sample_count) {
    (void)samples;
    (void)sample_count;
    return 0u;
}

uint32_t synth_audio_queued_samples(void) {
    return 0u;
}

void synth_audio_clear(void) {}

void synth_audio_close(void) {}

#endif
