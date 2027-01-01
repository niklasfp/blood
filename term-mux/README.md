# term-mux

A standalone **scriptable terminal multiplexer & live PTY workbench** built in [Blood](https://github.com/anomalyco/blood), combining an **edge-to-edge Ghostty/Zellij-style Metal GPU tiling layout** (`pkg/ui` + `pkg/ui.terminal`), **real interactive POSIX PTY shells** (`pkg/pty`), **full VT100/xterm 24-bit truecolor emulation** (`pkg/vt`), and a **capability-isolated Lua 5.1 scripting host** (`pkg/lua` with `caps: []`).

## Screenshots

### Native Metal GPU GUI (`--screenshot`, Retina 2x — `2760×1720`)

#### Edge-to-Edge 4-Pane Workspace — Dark Obsidian + Electric Indigo
![Edge-to-edge 4-pane Ghostty/Zellij terminal multiplexer in Dark Obsidian with Electric Indigo 1px focus rim, minimal 32pt macOS titlebar, and bottom Zellij status strip](assets/gui-multipane-dark.png)

#### Live Sandboxed Lua 5.1 Console Drawer (`⌃L` / `:`)
![Docked Lua 5.1 Console Drawer with sandbox isolation proof, proportional scrollbar, quick-action chips, live editable command prompt, and live pane rename mutation](assets/gui-lua-repl.png)

#### Light Porcelain Mode + Mint Emerald Accent
![Light Porcelain mode with Mint Emerald accent synchronized across all 4 VT100 terminal panes, 1px focus border, cursors, and Zellij bottom strip](assets/gui-light-emerald.png)

#### Theme & Accent Studio — Blood Crimson
![Frosted Theme & Accent Studio modal over the tiling multiplexer with Dark/Light switcher and 6 live accent presets with Blood Crimson active](assets/gui-theme-studio.png)

## Architecture & Highlights

- **Binary Split-Tree Layout Engine (`layout.blood`)**:
  - Uniquely owned recursive `LayoutNode` (`Leaf` / `Split`) with zero reference counts.
  - Horizontal & vertical splits, basis-point ratio clamping (`2000..=8000` bps = `0.20..=0.80`) enforced by `ensures` contracts and `@budget(max_heap_allocs: 0)`.
  - Geometric directional focus (`Left`/`Right`/`Up`/`Down`), pane close reparenting (never dropping below 1 pane), zoom toggle, and exact integer-pixel viewport tiling (`compute_rects`).
- **Live Interactive PTY Shells & VT100 24-Bit Emulation (`session.blood`)**:
  - Real macOS `/bin/zsh` (or `$SHELL`) PTY sessions spawned via `pkg/pty` + `ui.terminal.LocalSession` with `TERM=xterm-256color`, `COLORTERM=truecolor`, and non-blocking reads woken instantaneously via `ui.Window.watch_fd`.
  - **Linear PTY resource safety**: `LivePty` and `PtyTable` are `linear struct`s backed by `Vec.new_linear<LivePty>()`, so Blood's compiler statically guarantees every child shell and FD watcher is cleanly closed on pane close and exit (`kill_and_close` + `FdWake.close`).
  - Full `pkg/vt` + `pkg/ui.terminal.view_pane` GPU rendering for 24-bit ANSI/SGR, bold/dim/italic, box-drawing cell art, cursors, scrollback, and custom Dark/Light palettes.
- **Capability-Isolated Lua 5.1 Host (`lua_host.blood`)**:
  - `pkg/lua` is declared with **`caps: []`** in `package.blood` — compile-time zero ambient host access (`io`, `os`, `dofile`, `loadfile`, `package` are all `nil`), plus strict runtime limits (`250,000` steps, `64` stack depth, `8 MiB` memory cap).
  - Bridges only safe `mux.*` commands across a `std.sync.Mutex`-backed `lua.Host` layer:
    - `mux.split_v([ratio])`, `mux.split_h([ratio])`, `mux.close_pane()`
    - `mux.focus("left"|"right"|"up"|"down"|id)`, `mux.zoom([bool])`
    - `mux.theme("dark"|"light")`, `mux.accent("indigo"|"emerald"|"crimson"|"amber"|"cyan"|"rose")`
    - `mux.pane_count()`, `mux.rename_pane(title)`, `mux.send_text(str)`, `mux.info()`, `mux.clear()`, `mux.help()`
- **Edge-to-Edge Ghostty / Zellij GPU Chrome (`gui_app.blood`)**:
  - Native macOS `ui.SurfaceMode.Standard { unified_toolbar: true, min_w_pt: 1080.0, min_h_pt: 680.0 }` with a minimal `32pt` full-bleed top titlebar (`Window.set_traffic_light_inset` + `Window.titlebar_insets()` dynamic safe inset), semantic `ui.View.cursor` pointer shapes (`.Pointer`, `.Text`, `.ResizeEW`, `.ResizeNS`), and compact `28pt` bottom Zellij-style status & Lua command strip.
  - Zero-padding edge-to-edge terminal grid with razor-thin `1px` active focus borders, draggable splitters (`v.on_drag`), collapsible Lua 5.1 Console Drawer (`v.field` + proportional vertical scrollbar), and live Dark/Light + 6-accent Theme Studio.
- **Formal Verification & Testing (`verify_tests.blood`)**:
  - Exhaustive BFS state-space model checking (`Spec.explore`) with deadlock freedom.
  - Tarjan SCC temporal liveness (`Spec.liveness`) proving overlays always dismiss and zoom always exits under fairness.
  - Formal conformance replay (`Spec.conform`) against the real `SplitTree` engine.
  - Fail-first mutation gate (`verify.breaks`) confirming a planted zero-pane bug is caught.
  - 250-trial `verify.property` PBT over random split/resize/close/focus/zoom sequences proving exact area-conserving viewport tiling with zero overlaps.
  - `@budget(max_heap_allocs: 0)` verification, real `pkg/vt` 24-bit SGR test, real `pkg/lua` sandbox & runaway-loop test, guarded real `pkg/pty` live shell test, and headless `ui.FakeShell` GUI test.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, Apple Clang 21, `blood 0.0.30 (#76630ce8)`, release builds optimized by default):

### Toolchain & Test Loop Times

| Command | Time | Result |
|---|---|---|
| `blood check` (warm) | **325 ms** | `ok: check` |
| `blood lint` | **177 ms** | `ok: 0 lint findings` |
| `blood test` (all 8 tests, uncached `BLOOD_NO_VERDICT_CACHE=1`) | **13.22 s** | `8 passed, 0 failed` (BFS + Tarjan liveness + conformance + mutation gate + 250-trial PBT + zero-alloc + VT24 + Lua 5.1 sandbox + live PTY + `FakeShell`) |

### Build Times & Executable Sizes

| Target Entrypoint | Profile | Build Time | Executable Size | Contents |
|---|---|---|---|---|
| `term_mux.main` | Release (`blood build --release`) | **36.16 s** | **3.19 MiB** (`3,347,753 B`) | Native Metal GPU `pkg/ui` + `pkg/ui.terminal` + `pkg/vt` + `pkg/pty` + embedded `pkg/lua` 5.1 |
| `term_mux.main` | Dev (`blood build --dev`) | **3.43 s** | **11.47 MiB** (`12,032,105 B`) | Unoptimized `-O0` debug build |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint |
|---|---|---|---|
| CLI `--help` startup | **0.15 s** | **4.61 MiB** (`4,833,280 B`) | **1.73 MiB** (`1,818,984 B`) |
| Headless `--lua SCRIPT` (Lua 5.1 VM + `SplitTree` + 4 panes) | **< 10 ms** | **5.89 MiB** (`6,176,768 B`) | **2.13 MiB** (`2,228,608 B`) |
| 4× Retina 2x (`2760×1720`) Metal GPU PNG renders (`--screenshot`) | **0.36 s** | **91.92 MiB** (`96,387,072 B`) | **82.83 MiB** (`86,852,328 B`) |

> **Note on GPU memory:** Each Retina 2x Metal offscreen framebuffer is `2760×1720` BGRA (~19 MiB plus PNG encode scratch and Metal driver textures), while headless CPU+Lua execution uses only **2.17 MiB** peak footprint.

## Running

Run commands from inside `term-mux/`:

```sh
# Launch native GPU multiplexer with real interactive live PTY shells (default)
blood run

# Launch 4-pane 24-bit ANSI showcase workspace
blood run -- --demo

# Execute a sandboxed Lua 5.1 script headlessly
blood run -- --lua "mux.split_v(0.6); mux.theme('light'); mux.accent('emerald'); print(mux.pane_count())"

# Render 4 headless Retina 2x Metal GPU screenshots
blood run -- --screenshot assets

# Show CLI help
blood run -- --help
```

## Testing & Verification

```sh
blood check
blood lint
blood test
blood build -o /tmp/term-mux
```

## Keybindings (GUI)

| Key | Action |
|---|---|
| `⌘D` / `⌘⇧D` | Split focused pane vertically / horizontally (spawns live PTY) |
| `⌘W` | Close focused pane (reparents sibling; closes PTY cleanly) |
| `⌘Z` | Toggle focused pane zoom |
| `⌃L` / `⌘L` | Toggle docked Lua 5.1 Sandbox Console Drawer |
| `⌘P` | Open frosted Theme & Accent Studio |
| `⌘T` / `⌘⇧T` | Cycle accent preset / Toggle Dark ↔ Light mode |
| `⌘[` / `⌘]` / `⌘←↑↓→` | Focus previous / next / adjacent pane |
| `⌘1` – `⌘8` | Focus pane by index |
| `Esc` | Close Lua Console Drawer or Theme Studio modal |
