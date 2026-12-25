# chaos-gateway

A standalone **Capability-Sandboxed API Gateway, Deterministic Chaos Simulator & Live Telemetry Cockpit** built in [Blood](https://github.com/anomalyco/blood), shipping a **native Metal/GPU Liquid-Glass GUI** (`pkg/ui`), a **24-bit truecolor Terminal UI** (`pkg/tui`), and a **deterministic CLI simulation runner** (`--sim`) in a single 2.70 MiB native binary.

## Screenshots

### Native Metal GPU Liquid-Glass Cockpit (`--screenshot`, Retina 2x)

#### Telemetry Cockpit — Thundering Herd + Recovery (Dark Obsidian + Electric Indigo)
![Dark Obsidian + Electric Indigo cockpit showing RPS surge & 429 rate-limit curve on vector sparkline, pkg/metrics latency histogram, TinyLFU cache KPIs, and OTel trace span waterfall](assets/gui-cockpit-dark.png)

#### Cascading 5xx Outage Storm — Tripped Circuit Breakers (Dark Obsidian + Blood Crimson)
![Dark Obsidian + Blood Crimson storm view showing OPEN and CLOSED circuit-breaker badges, 12 live CLOSED/OPEN/HALF-OPEN transitions, 5xx fault spikes, and multi-retry OTel span waterfall](assets/gui-chaos-storm.png)

#### Light Porcelain Glass — Latency Spike Storm (Light Mode + Arctic Cyan)
![Light Porcelain Glass + Arctic Cyan cockpit showing 689ms p99 tail latency spike histogram and multi-segment jittered backoff retry waterfall bars](assets/gui-light-cyan.png)

#### Frosted Liquid-Glass Theme & Accent Studio (`frost: 0.82`)
![Frosted macOS Liquid Glass Theme & Accent Studio modal with Dark/Light switcher and 6 live accent presets floating over the telemetry cockpit](assets/gui-theme-studio.png)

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
- **Dual Frontends Sharing One Elm/TEA Reducer ([`state.blood`](state.blood), [`gui_app.blood`](gui_app.blood), [`tui_app.blood`](tui_app.blood))**:
  - **Metal GPU GUI**: Unified macOS Liquid-Glass toolbar with traffic-light clearance (`unified_toolbar: true`), animated GPU telemetry orb, vector `v.canvas` RPS/error sparklines with translucent gradient fills, 10-bucket `pkg/metrics` latency histogram, proportional multi-segment OTel trace waterfall bars, draggable vertical Liquid-Glass splitter (`v.on_drag`), Dark/Light + 6 live accent presets (`Theme & Accent Studio`), and Capability Audit modal.
  - **24-bit Truecolor TUI**: Live KPI telemetry ribbon, Unicode RPS/p95 sparklines, colored histogram bars, circuit-breaker badges & transition feed, OTel waterfall with `traceparent`, resizable panes (`<`/`>`), and headless `--tui-dump`.
- **Formal Verification & Testing ([`verify_tests.blood`](verify_tests.blood))**:
  - **Exhaustive BFS (`Spec.explore`)**: Explores all 12 reachable states of the Circuit Breaker FSM and proves safety (`Open` never admits traffic, `Closed` failure count `< threshold`, `HalfOpen` recovery count `< recovery_threshold`, deadlock freedom).
  - **Tarjan SCC Liveness (`Spec.liveness`)**: Formally proves **`Open ~> Closed`** circuit-breaker recovery under **Weak Fairness** (`Heal`, `Cooldown`, `ProbeRecovery`).
  - **Conformance (`Spec.conform`)**: Replays every reachable edge of the explored formal state space against the real `chaos_gateway.gateway.CircuitBreaker` transitions.
  - **Mutation Gate (`verify.breaks`)**: Proves that planting an `Open`-state traffic leak is deterministically caught.
  - **Property-Based Testing (`verify.property`)**: 120 trials for `ratelimit.Limiter` burst + `retry_after_ns` invariants, 100 trials for bounded `cache.Cache` (TinyLFU) capacity, and 24 multi-seed trials for bit-for-bit deterministic chaos simulation reproducibility.
  - **Zero-Allocation Budget (`@budget(max_heap_allocs: 0)`)**: Verifies 0 heap allocations across 1,000+ circuit-breaker transitions and weighted backend selections.
  - **Headless UI/TUI Tests**: `tui.TestApp` and `ui.FakeShell` tests covering all tabs, scenarios, Theme Studio, and Capability Audit.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, `blood 0.0.23`, release builds optimized by default):

### Toolchain & Test Loop Times

| Command | Time | Result |
|---|---|---|
| `blood check` | **0.30 s** | `ok: check` (full type, ownership, contract, and effect check) |
| `blood lint` | **0.90 s** | `ok: 0 lint findings` across all 8 `.blood` modules |
| `blood test` (all 9 tests, uncached `BLOOD_NO_VERDICT_CACHE=1`) | **4.66 s** | `9/9 passed` (BFS model check, Tarjan `Open ~> Closed` liveness, real breaker conformance, mutation gate, 244 PBT trials, zero-alloc budget, CLI parser, headless GUI & TUI tests) |

### Build Times & Executable Sizes

| Target Entrypoint | Profile | Build Time | Executable Size | Contents |
|---|---|---|---|---|
| `chaos_gateway.main` | Release (`blood build`) | **6.28 s** | **2.70 MiB** (`2,833,742 B`) | Unified Metal GPU GUI + 24-bit TUI + CLI Chaos Simulator |
| `chaos_gateway.main` | Dev (`blood build --dev`) | **1.14 s** | **6.04 MiB** (`6,331,390 B`) | Unoptimized `-O0` debug build |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint |
|---|---|---|---|
| CLI `--help` startup | **160 ms** | **4.73 MiB** (`4,964,352 B`) | **1.73 MiB** (`1,818,984 B`) |
| `--sim cascading-5xx --seed 42 --ticks 48` (full 48-tick sim + TinyLFU + Prometheus + OTLP JSON) | **< 10 ms** | **6.05 MiB** (`6,340,608 B`) | **2.28 MiB** (`2,392,424 B`) |
| `--screenshot` (4× Retina 2x `2760×1720` Metal GPU PNG renders) | **540 ms** | **91.80 MiB** (`96,256,000 B`) | **87.06 MiB** (`91,292,392 B`) |

> **Note on GPU memory:** The Retina 2x headless Metal surface renders at `2760×1720` BGRA (~19 MiB per framebuffer + PNG encode buffer + Metal driver textures), whereas the full CPU gateway simulation (`--sim`) runs in **2.28 MiB** peak memory footprint and **< 10 ms**.

## Running

Run all commands from inside `chaos-gateway/`:

```sh
# Launch native Metal GPU Liquid-Glass cockpit (default)
blood run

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
