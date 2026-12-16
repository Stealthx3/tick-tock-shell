// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Records what a sink is given, sample for sample, and when: ttsoundrecord
// <sink> <out> <seconds>. Until SIGTERM, SIGINT or the time is up; then writes
//   <out>.f32    the samples, 32-bit float, two channels, 48 kHz
//   <out>.clock  one line per cycle: first frame, the cycle's start in
//                microseconds of the monotonic clock, its length in frames,
//                and the graph's own count of cycles: a jump in it is a cycle
//                the recorder missed; a jump in time alone, one the graph did
//   <out>.nodes  each change of a node's state: at, name, state
// The clock says when a stream gives the graph a sample, not when the recorder
// gets it: the recorder first plays one sample of its own and takes off the
// time that needed to come back ("path" on stdout). A real device adds its own
// buffer after that.
// With the sink "-" it records nothing and only follows the nodes, for a look
// at the graph at rest: a recorder keeps the sink running.

#include <pipewire/pipewire.h>
#include <spa/param/audio/format-utils.h>

#include <atomic>
#include <cmath>
#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <algorithm>
#include <list>
#include <string>
#include <vector>

namespace
{
constexpr uint32_t Rate = 48000;
FILE *g_nodesOut = nullptr;

long long nowUs()
{
    timespec ts{};
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1000000LL + ts.tv_nsec / 1000;
}

struct Cycle {
    size_t frame;
    uint64_t nsec;
    uint32_t length;
    uint64_t count;
};

struct Node {
    std::string name;
    std::string state;
    pw_proxy *proxy = nullptr;
    spa_hook listener{};
};

struct Recorder {
    pw_main_loop *loop = nullptr;
    pw_stream *stream = nullptr;
    pw_registry *registry = nullptr;
    spa_io_position *position = nullptr;
    std::vector<float> samples; // touched before the recording: no page faults in it
    size_t frames = 0;
    std::vector<Cycle> cycles;
    std::list<Node> nodes;
    // The recorder's own sample, there and back.
    pw_stream *ping = nullptr;
    spa_io_position *pingPosition = nullptr;
    std::atomic<uint64_t> sent{0};
    std::atomic<int64_t> path{-1}; // ns
};

void onIo(void *data, uint32_t id, void *area, uint32_t)
{
    if (id == SPA_IO_Position)
        static_cast<Recorder *>(data)->position = static_cast<spa_io_position *>(area);
}

void onPingIo(void *data, uint32_t id, void *area, uint32_t)
{
    if (id == SPA_IO_Position)
        static_cast<Recorder *>(data)->pingPosition = static_cast<spa_io_position *>(area);
}

void onPing(void *data)
{
    auto *r = static_cast<Recorder *>(data);
    pw_buffer *b = pw_stream_dequeue_buffer(r->ping);
    if (!b)
        return;
    const spa_data &d = b->buffer->datas[0];
    if (auto *out = static_cast<float *>(d.data); out) {
        uint32_t n = d.maxsize / (2 * sizeof(float));
        if (b->requested)
            n = std::min<uint32_t>(n, uint32_t(b->requested));
        std::memset(out, 0, n * 2 * sizeof(float));
        // Once the recording runs: from then on it misses nothing.
        if (r->sent == 0 && r->pingPosition && r->cycles.size() > 4) {
            out[0] = out[1] = 0.5f;
            r->sent = r->pingPosition->clock.nsec;
        }
        d.chunk->offset = 0;
        d.chunk->stride = 2 * sizeof(float);
        d.chunk->size = n * 2 * sizeof(float);
    }
    pw_stream_queue_buffer(r->ping, b);
}

void onPingOver(void *data, uint64_t)
{
    auto *r = static_cast<Recorder *>(data);
    if (r->ping && r->path >= 0) {
        pw_stream_destroy(r->ping);
        r->ping = nullptr;
        std::printf("path %.2f ms\n", double(r->path) / 1e6);
        std::fflush(stdout);
    }
}

void onProcess(void *data)
{
    auto *r = static_cast<Recorder *>(data);
    pw_buffer *b = pw_stream_dequeue_buffer(r->stream);
    if (!b)
        return;
    const spa_data &d = b->buffer->datas[0];
    if (d.data && r->position) {
        const uint32_t n = d.chunk->size / (2 * sizeof(float));
        if (r->frames + n <= r->samples.size() / 2 && r->cycles.size() < r->cycles.capacity()) {
            std::memcpy(r->samples.data() + r->frames * 2, static_cast<const char *>(d.data) + d.chunk->offset, n * 2 * sizeof(float));
            if (r->path < 0 && r->sent > 0) {
                float *at = r->samples.data() + r->frames * 2;
                for (uint32_t i = 0; i < n; ++i) {
                    if (std::fabs(at[i * 2]) > 0.4f) {
                        r->path = int64_t(r->position->clock.nsec + i * 1000000000ULL / Rate) - int64_t(r->sent);
                        at[i * 2] = at[i * 2 + 1] = 0;
                        break;
                    }
                }
            }
            r->cycles.push_back({r->frames, r->position->clock.nsec, n, r->position->clock.cycle});
            r->frames += n;
        }
    }
    pw_stream_queue_buffer(r->stream, b);
}

void onNodeInfo(void *data, const pw_node_info *info)
{
    auto *node = static_cast<Node *>(data);
    const std::string state = pw_node_state_as_string(info->state);
    if (state == node->state)
        return;
    node->state = state;
    std::fprintf(g_nodesOut, "%lld\t%s\t%s\n", nowUs(), node->name.c_str(), state.c_str());
    std::fflush(g_nodesOut);
}
const pw_node_events nodeEvents = [] {
    pw_node_events e{};
    e.version = PW_VERSION_NODE_EVENTS;
    e.info = onNodeInfo;
    return e;
}();

void onGlobal(void *data, uint32_t id, uint32_t, const char *type, uint32_t, const spa_dict *props)
{
    auto *r = static_cast<Recorder *>(data);
    if (std::strcmp(type, PW_TYPE_INTERFACE_Node) != 0)
        return;
    const char *name = props ? spa_dict_lookup(props, PW_KEY_NODE_NAME) : nullptr;
    Node &node = r->nodes.emplace_back();
    node.name = name ? name : "?";
    node.proxy = static_cast<pw_proxy *>(pw_registry_bind(r->registry, id, type, PW_VERSION_NODE, 0));
    if (node.proxy)
        pw_node_add_listener(reinterpret_cast<pw_node *>(node.proxy), &node.listener, &nodeEvents, &node);
}

void quit(void *data, int)
{
    pw_main_loop_quit(static_cast<Recorder *>(data)->loop);
}
void onTime(void *data, uint64_t)
{
    quit(data, 0);
}
} // namespace

int main(int argc, char **argv)
{
    if (argc != 4) {
        std::fprintf(stderr, "usage: ttsoundrecord <sink or -> <out> <seconds>\n");
        return 2;
    }
    pw_init(nullptr, nullptr);
    Recorder r;
    const std::string sink = argv[1], out = argv[2];
    const int seconds = std::atoi(argv[3]);
    g_nodesOut = std::fopen((out + ".nodes").c_str(), "w");
    if (!g_nodesOut)
        return 1;
    r.loop = pw_main_loop_new(nullptr);
    pw_loop *loop = pw_main_loop_get_loop(r.loop);
    pw_loop_add_signal(loop, SIGTERM, quit, &r);
    pw_loop_add_signal(loop, SIGINT, quit, &r);
    timespec end{seconds, 0};
    pw_loop_update_timer(loop, pw_loop_add_timer(loop, onTime, &r), &end, nullptr, false);
    pw_context *context = pw_context_new(loop, nullptr, 0);
    pw_core *core = pw_context_connect(context, nullptr, 0);
    if (!core) {
        std::fprintf(stderr, "ttsoundrecord: no PipeWire\n");
        return 1;
    }
    r.registry = pw_core_get_registry(core, PW_VERSION_REGISTRY, 0);
    spa_hook registryListener{};
    pw_registry_events registryEvents{};
    registryEvents.version = PW_VERSION_REGISTRY_EVENTS;
    registryEvents.global = onGlobal;
    pw_registry_add_listener(r.registry, &registryListener, &registryEvents, &r);

    pw_stream_events events{};
    events.version = PW_VERSION_STREAM_EVENTS;
    events.process = onProcess;
    events.io_changed = onIo;
    spa_hook listener{};
    if (sink != "-") {
        r.samples.assign(size_t(seconds + 1) * Rate * 2, 0.0f);
        r.cycles.reserve(size_t(seconds + 1) * Rate / 16);
        r.stream = pw_stream_new(core, "ttsoundrecord",
                                 pw_properties_new(PW_KEY_MEDIA_TYPE, "Audio", PW_KEY_MEDIA_CATEGORY, "Capture", PW_KEY_MEDIA_ROLE, "Production",
                                                   PW_KEY_STREAM_CAPTURE_SINK, "true", PW_KEY_TARGET_OBJECT, sink.c_str(), PW_KEY_NODE_DONT_RECONNECT, "true", nullptr));
        pw_stream_add_listener(r.stream, &listener, &events, &r);
        uint8_t buffer[1024];
        spa_pod_builder builder = SPA_POD_BUILDER_INIT(buffer, sizeof buffer);
        spa_audio_info_raw info{};
        info.format = SPA_AUDIO_FORMAT_F32;
        info.rate = Rate;
        info.channels = 2;
        info.position[0] = SPA_AUDIO_CHANNEL_FL;
        info.position[1] = SPA_AUDIO_CHANNEL_FR;
        const spa_pod *params[1] = {spa_format_audio_raw_build(&builder, SPA_PARAM_EnumFormat, &info)};
        pw_stream_connect(r.stream, PW_DIRECTION_INPUT, PW_ID_ANY,
                          pw_stream_flags(PW_STREAM_FLAG_AUTOCONNECT | PW_STREAM_FLAG_MAP_BUFFERS | PW_STREAM_FLAG_RT_PROCESS), params, 1);
        static pw_stream_events pingEvents{};
        pingEvents.version = PW_VERSION_STREAM_EVENTS;
        pingEvents.process = onPing;
        pingEvents.io_changed = onPingIo;
        static spa_hook pingListener{};
        r.ping = pw_stream_new(core, "ttsoundrecord-ping",
                               pw_properties_new(PW_KEY_MEDIA_TYPE, "Audio", PW_KEY_MEDIA_CATEGORY, "Playback", PW_KEY_TARGET_OBJECT, sink.c_str(), nullptr));
        pw_stream_add_listener(r.ping, &pingListener, &pingEvents, &r);
        uint8_t pingBuffer[1024];
        builder = SPA_POD_BUILDER_INIT(pingBuffer, sizeof pingBuffer);
        params[0] = spa_format_audio_raw_build(&builder, SPA_PARAM_EnumFormat, &info);
        pw_stream_connect(r.ping, PW_DIRECTION_OUTPUT, PW_ID_ANY,
                          pw_stream_flags(PW_STREAM_FLAG_AUTOCONNECT | PW_STREAM_FLAG_MAP_BUFFERS | PW_STREAM_FLAG_RT_PROCESS), params, 1);
        timespec often{0, 50000000};
        pw_loop_update_timer(loop, pw_loop_add_timer(loop, onPingOver, &r), &often, &often, false);
    }
    pw_main_loop_run(r.loop);
    if (r.stream) {
        pw_stream_disconnect(r.stream);
        if (FILE *f = std::fopen((out + ".f32").c_str(), "wb")) {
            std::fwrite(r.samples.data(), 2 * sizeof(float), r.frames, f);
            std::fclose(f);
        }
        if (FILE *f = std::fopen((out + ".clock").c_str(), "w")) {
            for (const Cycle &c : r.cycles)
                std::fprintf(f, "%zu %llu %u %llu\n", c.frame, static_cast<unsigned long long>((c.nsec - uint64_t(std::max<int64_t>(0, r.path))) / 1000), c.length, static_cast<unsigned long long>(c.count));
            std::fclose(f);
        }
    }
    std::fclose(g_nodesOut);
    return 0;
}
