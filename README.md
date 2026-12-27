# Blood Experiments

A sandbox repository for testing, evaluating, and building **9 standalone native macOS & terminal apps** in the [Blood](https://github.com/anomalyco/blood) programming language (`0.0.23`, `macos-arm64`).

Every app is **100% standalone**, genuinely **works end-to-end** (real macOS CoreAudio playback, real HTTP/1.1 TCP server, real SQLite 3 + live multiline SQL editor, real interactive `/bin/zsh` PTY shells + sandboxed Lua 5.1, real live WGSL shader & 3D OpenPBR renderer, real `pkg/watch` + Knuth TeX + Mermaid + vector PDF 1.7 exporter, real Mach-O/ELF binary treemap & hex inspector), and features its own **distinct, purpose-built UI architecture** — plus full `pkg/verify` formal verification (BFS model checking, Tarjan SCC temporal liveness, real-reducer conformance, fail-first mutation gates, property-based testing, and `@budget(max_heap_allocs: 0)` zero-alloc proofs).

## Repository Architecture

Every experiment or app lives in its own top-level folder and is **completely standalone** (its own `package.blood`, `package.lock`, tests, `assets/` Retina GPU & TUI screenshots, and `README.md` with a measured build/memory/size report — no root `workspace.blood` and no cross-experiment coupling).

```text
.
├── .agents/skills/blood/   # Official Blood skill & references for coding agents
├── AGENTS.md               # Agent instructions, standalone rules & macOS chrome guidelines
├── .gitignore              # Ignores Blood stores, worktrees, native artifacts & env noise
├── git-browser/            # Liquid-Glass Git IDE + 24-bit TUI (GlintDiff highlighting)
├── glintdiff/              # Liquid-Glass, Crystal & Matte Git Review Studio (21 themes × 8 accents, SQLite .git/glintdiff.db)
├── shader-studio/          # Viewport-first WGSL Shader, 20 OpenPBR 3D Materials & Noise Lab
├── sql-workbench/          # TablePlus-style SQLite + Parquet + CSV IDE (live multiline SQL)
├── synth-daw/              # Teenage Engineering-style 8-ch Groovebox + real 48 kHz CoreAudio
├── chaos-gateway/          # Matte-Obsidian SRE NOC Wallboard + live HTTP/1.1 server (--serve)
├── md-studio/              # Editorial Paper & Ink Markdown + LaTeX + Mermaid + PDF Publisher
├── bin-inspector/          # Instruments-style Mach-O/ELF Squarified Treemap & Hex Inspector
└── term-mux/               # Ghostty/Zellij Frameless PTY Multiplexer + Sandboxed Lua 5.1
```

## Standalone Experiments & Benchmark Summary

Measured on Apple Silicon (`macos-arm64`, `blood 0.0.23`, release builds):

| Folder | Aesthetic & Live Engine | Tests & Lint | Release Size | Release Build | Peak CPU / GPU Memory | Report & Screenshots |
|---|---|---|---|---|---|---|
| [`git-browser/`](git-browser/README.md) | **Frosted macOS Liquid-Glass Git IDE** + 24-bit TUI · `pkg/git`, `pkg/diff`, GlintDiff syntax highlighting, scrollbars | `17/17` · `0` lint | **3.75 MiB** dual (**2.46 MiB** TUI) | **4.85 s** | **4.8 MiB** CLI · **100.7 MiB** RSS on `gitui` (2,633 commits) | [README](git-browser/README.md) |
| [`glintdiff/`](glintdiff/README.md) | **Liquid-Glass, Crystal & Matte Git + GitHub PR Review Studio** · macOS (Metal) / Linux (Vulkan `wgpu-native` v29) / Windows 11 (Direct3D 12), `21` themes × `8` accents (`168` combos), draggable splitters, scrollbars, real GPU 4-mode image compare, hierarchical Tree mode, real SQLite `.git/glintdiff.db` stale-hunk tracking, Review Queue + View Editor, GitHub PRs, Ed25519 Auto-Updater, Split/Unified word-diff, Overview Rail, AST symbols, Blame, Markdown/Mermaid | `151/151` · `0` lint | **10.41 MiB** macOS (**8.70 MiB** Linux · **10.17 MiB** Win) | **5.80 s** | **141.6 MiB** 13× Retina PNG (`123.2 MiB` footprint) | [README](glintdiff/README.md) |
| [`shader-studio/`](shader-studio/README.md) | **Viewport-First Shadertoy / Material Ball Studio** · live editable WGSL (`pkg/shader`), 20 OpenPBR 3D spheres (`pkg/materials`), fBm Noise Lab, 5× 3D `.cube` LUTs | `10/10` · `0` lint | **2.29 MiB** | **3.21 s** | **9.73 MiB** `--export` · **91.3 MiB** 5× Retina PNG | [README](shader-studio/README.md) |
| [`sql-workbench/`](sql-workbench/README.md) | **Edge-to-Edge TablePlus Data-IDE** + 24-bit TUI · live multiline SQL editor (`on_input`), `pkg/bsqlite`, `pkg/decimal`, `pkg/csv`, `pkg/parquet` | `10/10` · `0` lint | **7.84 MiB** dual (**6.56 MiB** TUI) | **20.30 s** | **3.11 MiB** TUI SQLite · **93.3 MiB** 4× Retina PNG | [README](sql-workbench/README.md) |
| [`synth-daw/`](synth-daw/README.md) | **Hardware Groovebox Faceplate** + 24-bit TUI · real live **48 kHz CoreAudio** (`AudioToolbox`), OLED scope/FFT, rotary encoders, 8×16 pads, bit-exact FLAC | `10/10` · `0` lint | **2.51 MiB** dual (**1.25 MiB** TUI) | **5.9 s** | **2.1 MiB** FLAC export · **88 MiB** 4× Retina PNG | [README](synth-daw/README.md) |
| [`chaos-gateway/`](chaos-gateway/README.md) | **Matte-Obsidian SRE NOC Wallboard** + 24-bit TUI · real live **HTTP/1.1 server (`--serve :8080`)**, TinyLFU cache, token bucket, OpenMetrics `/metrics`, OTel | `10/10` · `0` lint | **2.70 MiB** dual | **6.28 s** | **2.28 MiB** `--sim` · **87.1 MiB** 4× Retina PNG | [README](chaos-gateway/README.md) |
| [`md-studio/`](md-studio/README.md) | **Editorial Paper & Ink Studio** · Georgia Serif, live `ui.SharedDocument` editor, `pkg/watch`, Knuth `pkg/math.tex`, `pkg/mermaid`, vector **PDF 1.7** export | `8/8` · `0` lint | **4.25 MiB** | **3.01 s** | **2.05 MiB** `--export-pdf` · **80.5 MiB** 4× Retina PNG | [README](md-studio/README.md) |
| [`bin-inspector/`](bin-inspector/README.md) | **Instruments / Hopper Binary Profiler** + 24-bit TUI · `pkg/binfmt` Mach-O/ELF/DWARF, click-to-drill Squarified Treemap, Bloaty symbols, ARM64 Hex+ASCII | `10/10` · `0` lint | **2.96 MiB** dual (**1.63 MiB** TUI) | **3.73 s** | **8.14 MiB** `--inspect` (17.6 ms) · **87.4 MiB** 4× Retina PNG | [README](bin-inspector/README.md) |
| [`term-mux/`](term-mux/README.md) | **Ghostty / Zellij Frameless PTY Multiplexer** · real interactive `/bin/zsh` PTYs (`pkg/pty` + `pkg/vt`), binary split-tree, sandboxed **Lua 5.1** console (`caps: []`) | `8/8` · `0` lint | **3.62 MiB** | **2.79 s** | **2.17 MiB** `--lua` · **87.2 MiB** 4× Retina PNG | [README](term-mux/README.md) |

**Total across all 9 standalone experiments:** **234 / 234 tests passing**, **0 lint findings**, **60 macOS Metal + Linux Vulkan + Windows D3D12 + 24-bit truecolor TUI screenshots**, **zero shared workspace coupling**.

## Getting Started

Ensure Blood is on your `PATH`:

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood --version
```

Run any experiment from inside its directory:

```sh
cd synth-daw && blood run            # Live 48 kHz macOS CoreAudio groovebox!
cd chaos-gateway && blood run -- --serve 8080  # Live HTTP/1.1 gateway server!
cd term-mux && blood run             # Live interactive /bin/zsh PTY + Lua 5.1 mux!
cd md-studio && blood run            # Live Markdown + LaTeX + Mermaid + PDF studio!
cd sql-workbench && blood run        # Live multiline SQLite + Parquet + CSV IDE!
cd shader-studio && blood run        # Live WGSL + OpenPBR 3D + Noise studio!
cd bin-inspector && blood run        # Live Mach-O/ELF Treemap + Hex profiler!
cd glintdiff && blood run --release  # Live Liquid-Glass/Crystal/Matte Git review studio (21 themes × 8 accents)!
cd git-browser && blood run          # Live Git IDE (or --tui for terminal UI)!
```

Run the finish gate inside any experiment directory:

```sh
blood check
blood lint
blood test
blood build
```

## Updating Blood

```sh
blood update
```
