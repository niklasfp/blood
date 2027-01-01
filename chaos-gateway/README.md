# chaos-gateway

A standalone **Capability-Sandboxed Live HTTP/1.1 API Gateway, Deterministic Chaos Simulator & SRE NOC Wallboard** built in [Blood](https://github.com/anomalyco/blood), shipping a **real live HTTP/1.1 gateway server** (`--serve [PORT]` powered by `pkg/http`, `pkg/ratelimit`, `pkg/cache` TinyLFU, `pkg/metrics` OpenMetrics, and `pkg/otel`), a **matte-obsidian native Metal/GPU SRE NOC Ops Wallboard** (`pkg/ui`), a **24-bit truecolor Terminal UI** (`pkg/tui`), and a **deterministic CLI chaos runner** (`--sim`) in a single native binary.

## Screenshots

### Native Metal GPU SRE NOC Ops Wallboard (`--screenshot`, Retina 2x)

#### SRE NOC Wallboard — Thundering Herd + Recovery (Matte Obsidian + Electric Indigo)
![Matte-obsidian SRE NOC wallboard showing 5-cell top KPI ribbon, horizontal Fault Profile & 4-node Backend Fleet strip, dual RPS/Latency charts, Circuit Breaker transitions, and OTel Trace Waterfall with proportional vertical scrollbar](assets/gui-cockpit-dark.png)

#### Cascading 5xx Outage Storm — Tripped Circuit Breakers (Matte Obsidian + Blood Crimson)
![Matte-obsidian Blood Crimson storm view showing OPEN and CLOSED fleet health LEDs, 12 live CLOSED/OPEN/HALF-OPEN transitions, 5xx fault curves, and multi-retry OTel span waterfall](assets/gui-chaos-storm.png)

#### Light Industrial NOC — Latency Spike Storm (Light Mode + Arctic Cyan)
![Light industrial NOC wallboard showing 689ms p99 tail latency spike histogram and multi-segment jittered backoff retry waterfall bars](assets/gui-light-cyan.png)

#### NOC Theme & Accent Studio
![High-contrast NOC Theme & Accent Studio modal with Dark/Light switcher and 6 live accent presets](assets/gui-theme-studio.png)

### Terminal UI (`--tui`, captured from 24-bit truecolor `--tui-dump`)

#### TUI Ops Cockpit — Thundering Herd (Dark + Electric Indigo)
![24-bit truecolor Terminal UI cockpit showing Unicode RPS & p95 latency sparklines, pkg/metrics latency histogram, backend circuit-breaker badges, and OTel trace waterfall](assets/tui-cockpit.png)

#### TUI Chaos Storm — Cascading 5xx Outage (Dark + Blood Crimson)
![24-bit truecolor Terminal UI during Cascading 5xx Outage showing OPEN/CLOSED circuit breakers, 12 state transitions, and 503/200 retry waterfall traces](assets/tui-storm.png)

## Static Capability Security (`package.blood`)

Blood enforces **compile-time least-privilege authority** per dependency in [`package.blood`](package.blood). Adding a package that touches OS effects without declaring explicit `caps` or transitive `grants` is rejected before compilation:

| Dependency | Declared `caps` / `grants` | FFI | Gateway Role |
|---|---|---|---|
| `ratelimit` | **None (pure)** | None | Token-bucket ingress throttling (`ratelimit.Limiter`) |
| `cache` | **None (pure)** | None | Bounded Window-TinyLFU response cache (`cache.Cache`) |
| `metrics` | **None (pure)** | None | Lock-free counters, histograms & Prometheus exposition |
| `ui.tokens` | **None (pure)** | None | Shared design tokens for GUI and TUI |
| `verify` *(test-only)* | **None (pure)** | None | BFS model checking, Tarjan liveness, conformance & PBT |
| `schedule` | `[.Clock]` | None | Jittered exponential backoff retry schedules & drivers |
| `http` | `[.Clock, .Fs, .Net, .Process, .Random, .Scheduler]` + transitive grants `http -> tls` (`[.Fs]`), `http -> tls.io` (`[.Fs, .Net]`) | None | HTTP status lines (`http.status_line`) & W3C `http.ClientHeaders` |
| `otel` | `[.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler]` | None | Seeded trace/span IDs, W3C `traceparent`, OTLP JSON export |
| `terminal` + `tui` | `[.Env]` | `allow_ffi: true` | 24-bit truecolor terminal cockpit |
| `ui` | **None** | `allow_ffi: true`, `allow_callbacks: ["blood_ui_live_relayout_cb"]` | Native Metal GPU Liquid-Glass cockpit |

> **Pre-alpha note:** Blood is early pre-alpha with no backward-compatibility guarantees before 1.0, and its cryptography/TLS packages (`tls`, `tls.io`) are unaudited and must not be used for production security.

## Architecture & Highlights

- **Pure Gateway Decision Core ([`gateway.blood`](gateway.blood), [`model.blood`](model.blood))**:
  - Zero-allocation deterministic `CircuitBreaker` (`Closed` / `Open` / `HalfOpen`) with `requires`/`ensures` contracts (`breaker_new`, `breaker_on_tick`, `breaker_on_success`, `breaker_on_failure`, `breaker_allows`).
  - Weighted multi-backend routing (`select_backend_weighted`) with `ensures` postcondition guaranteeing only healthy, positive-weight routes are selected.
  - Wraps real Blood packages: `pkg/ratelimit` token-bucket limiter, `pkg/cache` Window-TinyLFU bounded cache, `pkg/schedule` jittered exponential backoff retry drivers, `pkg/metrics` lock-free counters/histograms/Prometheus text exposition, `pkg/otel` seeded spans/W3C `traceparent`/OTLP JSON, and `pkg/http` status lines & headers.
- **Deterministic Multi-Tick Chaos Simulator ([`sim.blood`](sim.blood))**:
  - Reproducible `XorShift64*` PRNG + seeded `otel.Tracer.seeded(...)` guarantee bit-for-bit identical metrics, histograms, breaker transitions, and trace IDs for any `(scenario, seed, ticks)` triple.
  - Four built-in fault profiles across 4 weighted virtual backends (`us-east-edge`, `us-west-core`, `eu-central-api`, `ap-south-mesh`):
    1. **Healthy Steady** (`healthy`)
    2. **Latency Spike Storm** (`latency-storm`)
    3. **Cascading 5xx Outage** (`cascading-5xx`)
    4. **Thundering Herd + Recovery** (`thundering-herd`)
- **Real Live HTTP/1.1 API Gateway Server ([`server.blood`](server.blood))**:
  - Run `blood run -- --serve 8080` (plaintext via `tls.Disabled`) or `blood run -- --serve 8443 --tls cert.pem key.pem` (cross-platform TLS 1.3 via `tls.awslc.Live` + `http.BoundServer.run_tls`) to bind a real `pkg/http` server with live `curl`-testable endpoints, configured with `otel.Sampler.from_env()` (`OTEL_TRACES_SAMPLER` / `OTEL_TRACES_SAMPLER_ARG`):
    - `GET /health` & `GET /status` — JSON fleet health, active chaos mode, `otel.USER_AGENT` (`OTel-OTLP-Exporter-blood/0.0.30`), OTLP standard resource (`otel.Resource.standard().merge(...)`), cumulative latency histogram summary (`otel.HistogramDataPoint.from_cumulative`), and per-backend circuit breaker states.
    - `GET /metrics` — Live OpenMetrics / Prometheus exposition from `pkg/metrics` (`chaos_gateway_http_requests_total`, `chaos_gateway_http_cache_hits_total`, `chaos_gateway_http_rate_limited_429_total`, `chaos_gateway_http_latency_ms` histogram).
    - `GET /v1/*` — Full data-plane pipeline: `pkg/ratelimit` token-bucket (`429` + `Retry-After`) → `pkg/cache` TinyLFU (`X-Cache: MISS` → `HIT`) → weighted routing over live `CircuitBreaker` nodes → W3C `traceparent` response header.
    - `POST /chaos/{healthy,storm,latency,herd,reset}` — Mutate live chaos fault injection, flush TinyLFU cache, tighten rate-limit buckets, trip circuit breakers with real `503`s, and reset back to healthy on the fly.
- **Dual Frontends Sharing One Elm/TEA Reducer ([`state.blood`](state.blood), [`gui_app.blood`](gui_app.blood), [`tui_app.blood`](tui_app.blood))**:
  - **Matte-Obsidian SRE NOC Wallboard (Metal GPU GUI)**: Distinct horizontal ops-wallboard architecture with full-bleed macOS unified titlebar (`unified_toolbar: true`, native `sh.set_traffic_light_inset` + `sh.titlebar_insets()` clearance with `84pt` Headless fallback, and `ui.PointerCursor` `.Pointer`/`.ResizeEW` feedback), 5-cell top KPI strip with color-coded LED bars, horizontal Fault Profile & 4-node Fleet Health bar, wide dual vector telemetry charts (`RPS & Fault Timeline` + `pkg/metrics` Latency Histogram), draggable bottom split console, proportional vertical scrollbar on the OTel Trace Waterfall, Dark/Light + 6 live accents, and Capability Audit modal.
  - **24-bit Truecolor TUI**: Live KPI telemetry ribbon, Unicode RPS/p95 sparklines, colored histogram bars, circuit-breaker badges & transition feed, OTel waterfall with `traceparent`, resizable panes (`<`/`>`), and headless `--tui-dump`.
- **Formal Verification & Testing ([`verify_tests.blood`](verify_tests.blood))**:
  - **Exhaustive BFS (`Spec.explore`)**: Explores all 12 reachable states of the Circuit Breaker FSM and proves safety (`Open` never admits traffic, `Closed` failure count `< threshold`, `HalfOpen` recovery count `< recovery_threshold`, deadlock freedom).
  - **Tarjan SCC Liveness (`Spec.liveness`)**: Formally proves **`Open ~> Closed`** circuit-breaker recovery under **Weak Fairness** (`Heal`, `Cooldown`, `ProbeRecovery`).
  - **Conformance (`Spec.conform`)**: Replays every reachable edge of the explored formal state space against the real `chaos_gateway.gateway.CircuitBreaker` transitions.
  - **Mutation Gate (`verify.breaks`)**: Proves that planting an `Open`-state traffic leak is deterministically caught.
  - **Property-Based Testing (`verify.property`)**: 120 trials for `ratelimit.Limiter` burst + `retry_after_ns` invariants, 100 trials for bounded `cache.Cache` (TinyLFU) capacity, and 24 multi-seed trials for bit-for-bit deterministic chaos simulation reproducibility.
  - **Zero-Allocation Budget (`@budget(max_heap_allocs: 0)`)**: Verifies 0 heap allocations across 1,000+ circuit-breaker transitions and weighted backend selections.
  - **Structured Logging & Multi-Signal OTel (`std.Log.Sim`, `otel.Sampler.from_env`, `otel.MemoryExporter`)**: Zero-dependency in-memory `std.Log.Sim` / `std.sim.Log` assertions for gateway request spans, breaker warnings, and min-level filtering; `otel.Sampler.from_env()` env-driven head sampling tests; and multi-signal `otel.MemoryExporter` (`export_traces`, `export_metrics`, `export_logs`) verification.
  - **Headless UI/TUI Tests**: `tui.TestApp` and `ui.FakeShell` tests covering all tabs, scenarios, Theme Studio, and Capability Audit.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, `blood 0.0.30`, release build with statically linked `tls.awslc`):

| Metric | Measured Result |
|---|---|
| `blood check` | **0.22 s** · `32.4 MiB` peak RSS (`ok: check`) |
| `blood lint` | **0.20 s** · `32.4 MiB` peak RSS (`ok: 0 lint findings`) |
| `blood test` (uncached `BLOOD_NO_VERDICT_CACHE=1`) | **4.80 s** · **14/14 passed** (BFS model check, Tarjan `Open ~> Closed` liveness, conformance, mutation gate, 244 PBT trials, zero-alloc budget, live HTTP/1.1 handler, native macOS arm64 `tls.awslc.Live` + `tls.Disabled`, `otel.Resource.standard()` + `HistogramDataPoint.from_cumulative` + `USER_AGENT`, `std.Log.Sim`/`std.sim.Log`, `otel.Sampler.from_env` + multi-signal `otel.MemoryExporter`, headless GUI & TUI tests) |
| `blood build --dev` | **5.59 s** · **10.99 MiB** (`11,527,662 B`) |
| `blood build --release` | **0.29 s** (warm) · **5.69 MiB** (`5,971,778 B`) unified GUI + TUI + HTTP/1.1 + AWS-LC TLS 1.3 binary |
| `--sim` CLI run (`/usr/bin/time -l`) | **10 ms** · **6.06 MiB** peak RSS (`2.31 MiB` peak memory footprint) |
| `--screenshot` (4× Retina 2x Metal GPU PNG renders, `/usr/bin/time -l`) | **460 ms** · **83.41 MiB** peak RSS (`73.59 MiB` peak memory footprint) |

## Running

Run all commands from inside `chaos-gateway/`:

```sh
# Launch native Metal GPU SRE NOC Ops Wallboard (default)
blood run

# Start REAL live HTTP/1.1 API gateway on 127.0.0.1:8080 (testable with curl!)
blood run -- --serve 8080
#   curl -i http://127.0.0.1:8080/health
#   curl -i http://127.0.0.1:8080/v1/catalog/featured   # 1st=MISS, 2nd=HIT (TinyLFU)
#   curl -i -X POST http://127.0.0.1:8080/chaos/storm   # inject 503s & trip breakers
#   curl -s http://127.0.0.1:8080/metrics               # live OpenMetrics exposition

# Launch full-screen 24-bit truecolor TUI cockpit
blood run -- --tui

# Run deterministic chaos simulation & print metrics report
blood run -- --sim cascading-5xx --seed 42 --ticks 48
blood run -- --sim thundering-herd --seed 42
blood run -- --sim latency-storm --seed 42
blood run -- --sim healthy --seed 42

# Render 4 Retina 2x Metal GPU screenshots
blood run -- --screenshot assets --seed 42

# Capture 24-bit truecolor ANSI TUI frames
blood run -- --tui-dump /tmp/tui-dump --seed 42

# Show CLI help
blood run -- --help
```

## Testing & Verification

```sh
blood check
blood lint
blood test
blood build
```

## Keybindings (Shared Across GUI & TUI)

| Key | Action |
|---|---|
| `1` – `4` | Switch tabs (`Cockpit`, `Backends`, `Traces`, `Chaos Lab`) |
| `s` / `f` | Cycle chaos fault-injection scenario |
| `r` | Re-roll deterministic simulation seed |
| `w` | Toggle simulation tick window (`48` / `60` / `72` / `84` / `96`) |
| `j` / `k` / `↑` / `↓` | Move selection across traces or backends |
| `<` / `>` | Resize left/right split panes (or drag glass splitter in GUI) |
| `t` / `T` / `p` | Cycle accent preset / Toggle Dark ↔ Light / Open Theme & Accent Studio |
| `c` | Open Blood Static Capability Sandbox audit modal |
| `?` / `Esc` / `q` | Help / Close modal / Quit |
