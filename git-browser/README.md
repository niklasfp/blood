# git-browser

A standalone dual-frontend **Git repository browser** (a la `gitui`) built in [Blood](https://github.com/anomalyco/blood), pairing a **native Metal/GPU desktop GUI** (`pkg/ui`) and a **full-screen Terminal UI** (`pkg/tui`) over a single shared Elm/TEA core and pure-Blood Git read engine (`pkg/git`).

## Screenshots

### Native Metal GPU GUI (`--screenshot`, Retina 2x)

#### Theme & Accent Studio — Dark Obsidian + Blood Crimson Accent
![Frosted Liquid Glass Theme & Accent Studio modal showing Dark/Light switcher and 6 live accent presets with Blood Crimson active](assets/gui-theme-studio.png)

#### Light Porcelain Glass — Light Mode + Mint Emerald Accent
![Light Porcelain Glass theme with Mint Emerald accent, draggable Liquid-Glass splitters, emerald Stage/Commit pills, and syntax-highlighted Blood diff](assets/gui-light-emerald.png)

#### Status Tab (Dark Obsidian + Electric Indigo)
![Status tab with Liquid Glass cards, draggable vertical and horizontal splitters, SF Symbols, emerald Stage & indigo Commit pills, and syntax-highlighted diff](assets/gui-status.png)

#### Commit Graph on `gitui-org/gitui` (2,633 Real Commits, 92 Branches/Tags)
![Log tab on real gitui repository with vector GPU commit graph, breathing HEAD halo, #1/2633 windowed virtualization, and Rust/TOML syntax-highlighted diff](assets/gui-gitui-log.png)

#### Side-by-Side Split Diff
![Side-by-side Split Diff view with paired deletions and additions](assets/gui-split-diff.png)

#### Frosted Liquid-Glass Quick Jump (`⌘P` / `/`)
![Frosted macOS Liquid Glass Quick Jump modal (frost: 0.82) with chromatic prism rim over pkg/fuzzy results](assets/gui-fuzzy-modal.png)

### Terminal UI (`--tui`, captured from 24-bit truecolor `--tui-dump`)

#### TUI Status Tab — Dark + Electric Indigo
![Terminal UI Status tab in Dark mode with Electric Indigo accent, resizable vertical splitter, velocity bar, and syntax-highlighted Blood diff](assets/tui-status.png)

#### TUI Commit Graph — Dark + Blood Crimson (48% Split)
![Terminal UI Commit Graph tab in Dark mode with Blood Crimson accent, multi-lane Unicode commit graph, and commit diff preview](assets/tui-log.png)

#### TUI Theme & Accent Studio — Light Mode + Mint Emerald
![Terminal UI Light mode with Mint Emerald accent and interactive Theme & Accent Studio modal overlay](assets/tui-theme.png)

## Highlights

- **100% shared core (`model.blood`, `state.blood`, `repo.blood`, `graph.blood`, `highlight.blood`)**:
  - Pure-Blood local Git reads via `pkg/git` (SIMD `.git/index` reader, `.pack`/`.idx`, refs, `git.rev.Walk` topological history up to 5,000 commits, `git.status`, `git.diff`) — zero `git` subprocesses for browsing.
  - Mutating actions (`stage`, `unstage`, `stage all`, `discard`, `commit`, `checkout`, `create branch`, `stash push/pop`) isolated behind a mockable `GitWrite` service using explicit-argv `std.sys.Process`.
  - Syntax-highlighted unified & side-by-side split diffs powered by `pkg/diff` and `pkg/syntax`.
  - Global fuzzy finder across tracked files, branches, tags, and commits powered by `pkg/fuzzy`.
  - Topological commit graph lane solver rendered as Unicode lanes (`●`, `◆`, `│`) in the TUI and cubic Bézier curves + glowing node rings on GPU `v.canvas` in the GUI.
- **Synchronized Dark/Light Theming & Live Accent Studio (`ThemeMode` + `AccentPreset`)**:
  - Instant Dark Obsidian / Light Porcelain switching (`T`) and **6 live accent presets** (`t` to cycle, `p` or the toolbar swatch pill to open **Theme & Accent Studio**): **Electric Indigo**, **Mint Emerald**, **Blood Crimson**, **Solar Amber**, **Arctic Cyan**, and **Neon Rose**.
  - Both frontends resolve every surface, specular glass rim, active tab gradient, splitter handle, selection highlight, syntax highlight, and modal glow from the shared `AppState.{theme_mode, accent}` state.
- **Two frontends in one binary**:
  - **GUI (`gui_app.blood`)**: Native Metal GPU desktop app showcasing Blood's **Liquid Glass** surfaces (`ui.Glass`, `ui.GlassRim` Fresnel glow + chromatic prism dispersion), Apple squircle corners, 2-stop GPU linear gradients, frosted blur modal overlays (`frost: 0.82` + slide-up `enter_dy`), native macOS **SF Symbols**, **draggable vertical & horizontal Liquid-Glass splitters** (`v.on_drag`), spring-animated `+add/-del` diff velocity bars (`v.spring_size()`), an animated GPU spinning/breathing brand emblem, windowed O(1)-per-frame virtualization for multi-thousand-commit histories, headless Retina 2x PNG screenshot capture (`--screenshot`), and a live **vector `v.canvas` commit graph** with GPU-drifting energy pulses (`Drift.Slide` + `Drift.Breathe`).
  - **TUI (`tui_app.blood`)**: Retained-frame 24-bit truecolor terminal app with a non-blocking background Git worker (`scope`/`fork` + `std.sync.Channel` + `terminal.WakeChannel`), resizable split panes (`<`/`>`, `{`/`}`), theme-aware panels/tabs/modals/toasts/hints, `+add/-del` block velocity meter, headless 24-bit ANSI frame capture (`--tui-dump DIR`), and `tui.TextInputState` inputs.
- **Formal verification & tests (`verify_tests.blood`, `repo_tests.blood`)**:
  - Exhaustive BFS state-space model checking (`Spec.explore`), Tarjan SCC temporal liveness (`Spec.liveness`), formal conformance replay against the real `state.reduce` (`Spec.conform`), fail-first mutation gate (`verify.breaks`), 570+ property-based testing trials with ShortLex shrinking (`verify.property`), `ensures` postconditions, `@budget(max_heap_allocs: 0)` zero-alloc checks, 1,200-commit DAG stress tests, headless `tui.TestApp` and `ui.FakeShell` tests, and real temporary `.git` E2E tests.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, Apple Clang 21, `blood 0.0.23`, release builds optimized by default):

### Toolchain & Test Loop Times

| Command | Time | Notes |
|---|---|---|
| `blood check` (warm) | **69.4 ms** | Full type, ownership, and effect check |
| `blood lint` | **60.8 ms** | 0 findings across all modules |
| `blood test` (all 17 tests, uncached `BLOOD_NO_VERDICT_CACHE=1`) | **2.78 s** | Includes BFS model check, Tarjan liveness, conformance replay, mutation gate, 570 PBT trials, 1,200-commit DAG stress test, zero-alloc theme cycling, real `.git` E2E, and headless GUI/TUI tests |

### Build Times & Executable Sizes

| Target Entrypoint | Profile | Build Time | Executable Size | Contents |
|---|---|---|---|---|
| `git_browser.tui.main` | Release (`blood build`) | **6.92 s** | **2.46 MiB** (`2,584,391 B`) | TUI + `pkg/git` + `diff` + `syntax` + `fuzzy` |
| `git_browser.gui.main` | Release (`blood build`) | **6.27 s** | **3.05 MiB** (`3,198,631 B`) | Metal GPU GUI + `pkg/git` + `diff` + `syntax` + `fuzzy` |
| `git_browser.main` | Release (`blood build`) | **4.85 s** *(warm LLVM)* | **3.75 MiB** (`3,928,472 B`) | **Unified Dual GUI + TUI** in one native binary |
| `git_browser.main` | Dev (`blood build --dev`) | **2.46 s** | **8.43 MiB** (`8,842,888 B`) | Unoptimized `-O0` debug build |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint |
|---|---|---|---|
| CLI `--help` startup | **181.5 ms** | **4.80 MiB** | **1.72 MiB** |
| **1,262-commit** packed repo (56 branches/tags) + 4× Retina 2x (2760×1720) Metal GPU PNG renders | **460.5 ms** | **90.69 MiB** | **87.09 MiB** |
| **`gitui-org/gitui`** (**2,633 real commits**, 92 branches/tags, 288 files) + 4× Retina 2x Metal GPU PNG renders | **592.5 ms** | **100.69 MiB** | **96.99 MiB** |

> **Note on GPU memory:** The Retina 2x headless Metal surface renders at `2760×1720` BGRA (~19 MiB per framebuffer + PNG encode buffer + Metal driver textures), so most of the ~87–97 MiB peak footprint during screenshot capture is GPU/Metal surface memory rather than Blood heap state (zero-RC 24-byte buffers keep CPU heap usage tiny).

## Running

Run commands from inside `git-browser/`:

```sh
# Launch native GPU GUI for the parent repo (or current dir by default)
blood run -- ..

# Launch full-screen TUI for the parent repo
blood run -- --tui ..

# Or invoke either frontend entrypoint directly
blood run git_browser.gui.main -- ..
blood run git_browser.tui.main -- ..

# Render 6 headless Retina 2x Metal GPU screenshots (Status, Log, Split Diff, Fuzzy Modal, Theme Studio, Light Emerald)
blood run -- --screenshot /tmp/shots ..

# Capture 3 real 24-bit truecolor ANSI TUI frames (Status Dark/Indigo, Log Dark/Crimson, Theme Studio Light/Emerald)
blood run -- --tui-dump /tmp/tui-shots ..

# Show CLI help
blood run -- --help
```

## Testing & Verification

```sh
blood check
blood lint
blood test
blood build -o /tmp/git-browser
```

## Keybindings (Shared Across GUI & TUI)

| Key | Action |
|---|---|
| `1` – `4` | Switch tabs: Status, Log, Branches, Files |
| `j` / `k` / `↑` / `↓` | Move selection (`g` / `G` jump top/bottom) |
| `Tab` | Toggle Unstaged ↔ Staged pane (or next tab) |
| `s` / `Space` | Stage or unstage selected file |
| `a` | Stage all changes |
| `x` | Discard unstaged changes / delete untracked file (with confirmation) |
| `c` | Open Commit dialog |
| `b` | Create & checkout new branch |
| `Enter` | Checkout selected branch (Branches tab) |
| `v` | Toggle Unified ↔ Side-by-side Split diff |
| `t` / `T` / `p` | Cycle accent preset / Toggle Dark ↔ Light mode / Open Theme & Accent Studio |
| `d` / `u` / `PgDn` / `PgUp` | Scroll diff or page commits/files |
| `<` / `>` / `{` / `}` | Resize sidebar / Unstaged-Staged split (or drag handles in GUI) |
| `/` or `⌘P` / `Ctrl+P` | Open global fuzzy finder (files, branches, commits) |
| `S` / `P` | Stash push / Stash pop |
| `r` | Refresh repository snapshot |
| `?` | Toggle keyboard shortcut help |
| `Esc` / `q` | Close modal / Dismiss toast / Quit |
