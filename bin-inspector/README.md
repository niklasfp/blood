# bin-inspector

A standalone dual-frontend **Native Mach-O / ELF / PE / AR & DWARF Binary Inspector** built in [Blood](https://github.com/anomalyco/blood), pairing a **native Metal/GPU Precision Instruments desktop GUI** (`pkg/ui`) and a **full-screen 24-bit truecolor Terminal UI** (`pkg/tui`) over a single shared Elm/TEA core, pure-Blood binary container & DWARF parser (`pkg/binfmt`), containment topology DAG (`pkg/graph`), and fuzzy symbol jump (`pkg/fuzzy`).

Designed around a **Precision Instruments / Memory-Map layout** (inspired by Bloaty, Apple Instruments, and Hopper): a **full-width Virtual-Memory Address-Space Ruler + Interactive Squarified Treemap** across the top half, paired with a synchronized **drill-down Symbols / Sections / DWARF & Deps table + real Hex/ASCII Byte Inspector** underneath.

## Screenshots

All 6 screenshots below were captured directly against **`bin-inspector`'s own compiled 2.96 MiB Mach-O 64 arm64 release binary**.

### Native Metal GPU GUI (`--screenshot`, Retina 2x)

#### Memory Map & Interactive Squarified Treemap — Dark Obsidian + Electric Indigo
![Full-width Virtual Memory Address-Space Ruler and Interactive Squarified Treemap over bin-inspector's own Mach-O arm64 binary, synchronized with real symbols and ARM64 Hex+ASCII bytes](assets/gui-treemap-dark.png)

#### Section Drill-Down (`__TEXT,__text`) — Dark Obsidian + Solar Amber
![Drilled into __TEXT,__text on the Squarified Treemap in Solar Amber accent, filtering to the 48 real __text symbols with Bloaty-style proportional size bars and live ARM64 prologue Hex+ASCII bytes](assets/gui-symbols-amber.png)

#### Light Porcelain Glass — Light Mode + Mint Emerald
![Light Porcelain Glass theme with Mint Emerald accent showing all 34 Mach-O sections (including __TEXT,__blood_blame and __LINKEDIT), proportional scrollbars, and live Hex+ASCII dump](assets/gui-light-emerald.png)

#### Frosted Liquid-Glass Theme & Accent Studio — Dark Obsidian + Blood Crimson
![Frosted Liquid Glass Theme & Accent Studio modal (frost: 0.82) with Dark/Light switcher and 6 live accent presets with Blood Crimson active](assets/gui-theme-studio.png)

### Terminal UI (`--tui`, captured from 24-bit truecolor `--tui-dump`)

#### TUI Overview — Sections + Memory Map + Hex (Dark + Electric Indigo)
![24-bit truecolor Terminal UI showing the proportional Unicode Memory-Map & Treemap bar, VM Address-Space Ruler, Sections table with Bloaty bars and proportional scrollbar, and aligned 16-byte Hex+ASCII inspector](assets/tui-overview.png)

#### TUI Symbols Drill-Down — `__TEXT,__text` (Dark + Solar Amber)
![24-bit truecolor Terminal UI drilled into __TEXT,__text symbols in Solar Amber accent with proportional vertical scrollbars and live ARM64 Hex+ASCII bytes](assets/tui-symbols.png)

## Highlights

- **Pure-Blood binary & DWARF parsing (`pkg/binfmt`)**:
  - **Mach-O 64** (thin & Universal/Fat slice selection): parses `mach_header_64`, `LC_SEGMENT_64`, `section_64`, synthetic `__LINKEDIT` coverage, `LC_SYMTAB` `nlist_64` symbols with per-section address-sorted byte size estimation and exact file offsets, `LC_DYLD_EXPORTS_TRIE` fallback, `LC_LOAD_DYLIB` / weak / re-export dependencies, `LC_UUID`, `LC_BUILD_VERSION`, `LC_MAIN` entry point, embedded `__DWARF,__debug_line`, and real **SHA-256 ad-hoc Code Signature verification** (`binfmt.verify_adhoc`).
  - **Unified symbol & DWARF index (`binfmt.Symbols.parse`)**: extracts Build IDs (`build_id()`), resolves function bounds & DWARF source lines (`find`, `find_line`, `offset_to_vaddr`), and falls back gracefully on stripped images (`Symbols.Error.Stripped { build_id }`) while surfacing the embedded Build ID in CLI, GUI, and TUI.
  - **ELF 64**, **PE32+**, and **Unix `ar` static archives**: parses program/section headers, `.symtab`/`.dynsym`, `DT_NEEDED`, `DT_GNU_HASH` (`exports_dynamic_symbols`), `.debug_line`, PE sections & DLL imports, and `.a` archive member headers via `binfmt.parse_ar_header` & `binfmt.ar_gnu_name_len` (Short, GNU `//` long names, BSD `#1/<len>`, and symbol tables) — with zero-panic safety on arbitrary corrupt or truncated bytes.
  - **Containment topology DAG (`pkg/graph`)**: models `Binary -> Segment -> Section -> Dylib` edges in `graph.DiGraph` and verifies DAG acyclicity (`is_acyclic`).
  - **Built-in rich demo profile**: launching with zero arguments loads a realistic arm64 Mach-O profile with authentic arm64 opcodes, DWARF lines, and dylibs.
- **Interactive Squarified Treemap (`treemap.blood`)**:
  - Bruls-Huizing-van Wijk Squarified Treemap solver rendered on GPU `v.canvas` with diagonal triangle shading (`c.tri`), glowing active-tile rim + sliding GPU shimmer (`Drift.Slide`), crisp overlaid vector typography (`v.paint_text`), and direct local-coordinate pointer hit-testing (`v.on_input` + `treemap.hit_test`).
  - Clicking any section block in the Treemap (or any segment chip in the VM Address-Space Ruler) immediately filters the bottom Symbols table to that section and seeks the Hex/ASCII inspector to its real file offset.
- **Fuzzy Symbol & Section Jump (`pkg/fuzzy`)**:
  - Press `/` or `⌘P` to live-filter and jump across every real symbol and section in the inspected binary, highlighting its Treemap block, selecting it in the table, and seeking the Hex/ASCII byte inspector to its exact offset.
- **Synchronized Dark/Light & 6 Accent Presets**:
  - Instant Dark Obsidian / Light Porcelain toggle (`T`) and 6 live accents (`t` to cycle, `p` for Theme & Accent Studio): **Electric Indigo**, **Mint Emerald**, **Blood Crimson**, **Solar Amber**, **Arctic Cyan**, and **Neon Rose**.
- **Two frontends + CLI inspector in one binary (`main.blood`)**:
  - **GUI (`gui_app.blood`)**: Native macOS Metal GPU desktop window (`ui.SurfaceMode.Standard { unified_toolbar: true }` with `sh.set_traffic_light_inset` + `sh.titlebar_insets()` dynamic macOS clearance and `ui.PointerCursor` `.Pointer`/`.ResizeNS`/`.ResizeEW` feedback), full-bleed Liquid-Glass titlebar, draggable horizontal & vertical splitters (`v.on_drag`), proportional vertical scrollbars on all virtualized panes, and headless Retina 2x PNG capture (`--screenshot`).
  - **TUI (`tui_app.blood`)**: Full-screen 24-bit truecolor terminal inspector with background async binary loader (`scope`/`fork` + `std.sync.Channel` + `terminal.WakeChannel`), Unicode Memory-Map & Bloaty bars, proportional vertical scrollbars, and headless 24-bit ANSI capture (`--tui-dump`).
  - **CLI (`--inspect BIN`)**: Prints a crisp structured binary & top-sections/top-symbols report to stdout in ~18 ms.
- **Formal verification & property-based tests (`verify_tests.blood`)**:
  - Exhaustive BFS model checking (`verify.spec.explore`, `deadlock: true`), Tarjan SCC temporal liveness (`Spec.liveness`), formal conformance replay against the real `bin_inspector.state.reduce` (`Spec.conform`), fail-first mutation gate (`verify.breaks`), **550 PBT trials** (`verify.property` proving Squarified Treemap positive dims / strict bounds / exact area coverage / zero pairwise overlaps, zero-panic corrupt-binary fuzzing across Mach-O/Fat/ELF/PE/AR/random bytes, and splitter clamping), `@budget(max_heap_allocs: 0)` zero-alloc verification, real macOS `/usr/bin/true` Mach-O inspection, and headless `ui.FakeShell` + `tui.TestApp` tests.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, Apple Clang, `blood 0.0.30`, release builds optimized by default):

### Toolchain & Test Loop Times

| Command | Time | Result |
|---|---|---|
| `blood check` (warm) | **0.15 s** | `ok: check` (full type, ownership & effect verification) |
| `blood lint` | **0.05 s** | `ok: 0 lint findings` across all modules |
| `blood test` (all 13 tests, uncached `BLOOD_NO_VERDICT_CACHE=1`) | **2.88 s** | `passed=13 failed=0 skipped=0 refused=0` (BFS model check, Tarjan liveness, real reducer conformance, mutation gate, 550 PBT trials, zero-alloc budget, real macOS Mach-O inspection, ELF64 `DT_GNU_HASH`, `binfmt.Symbols.parse` + stripped Build ID, `binfmt.parse_ar_header`/`ar_gnu_name_len`, headless GUI & TUI tests) |

### Build Times & Executable Sizes

| Target Entrypoint | Profile | Build Time | Executable Size | Contents |
|---|---|---|---|---|
| `bin_inspector.main` | Release (`blood build --release`) | **0.13 s** (warm) | **2.96 MiB** (`3,101,346 B`) | **Unified Dual GUI + TUI + CLI** in one native binary |
| `bin_inspector.main` | Dev (`blood build --dev`) | **2.52 s** | **6.76 MiB** (`7,093,630 B`) | Unoptimized `-O0` debug build |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint |
|---|---|---|---|
| CLI `--help` startup | **< 10 ms** | **4.59 MiB** (`4,816,896 B`) | **1.72 MiB** (`1,802,600 B`) |
| CLI `--inspect` (self-inspecting its own 2.96 MiB Mach-O binary + 752-page SHA-256 code-sig verify + `binfmt.Symbols.parse` + DAG) | **< 10 ms** | **11.62 MiB** (`12,189,696 B`) | **8.31 MiB** (`8,716,648 B`) |
| 2× 24-bit ANSI TUI frames (`--tui-dump`, 144×34 against own 2.96 MiB Mach-O binary) | **30 ms** | **12.80 MiB** (`13,418,496 B`) | **9.11 MiB** (`9,552,232 B`) |
| 4× Retina 2x (`2760×1720`) Metal GPU PNG renders (`--screenshot` against own 2.96 MiB Mach-O binary) | **510 ms** | **88.31 MiB** (`92,602,368 B`) | **78.33 MiB** (`82,133,736 B`) |

> **Note on GPU memory:** The headless Retina 2x Metal surface renders at `2760×1720` BGRA (~19 MiB per framebuffer + PNG encode buffer + Metal driver textures), whereas full Mach-O 64 parsing + 752-page SHA-256 signature verification + `binfmt.Symbols.parse` + TUI rendering stays at **9.11 MiB peak memory footprint**.

## Running

Run commands from inside `bin-inspector/`:

```sh
# Launch native Metal GPU GUI with the built-in demo Mach-O profile
blood run

# Inspect any real Mach-O, ELF, PE, or AR binary in the native Metal GPU GUI
blood run -- /usr/bin/true
blood run -- /path/to/binary

# Launch full-screen 24-bit truecolor Terminal UI
blood run -- --tui
blood run -- --tui /path/to/binary

# Print a fast structured CLI analysis to stdout
blood run -- --inspect /usr/bin/true

# Or invoke either frontend entrypoint directly
blood run bin_inspector.gui.main -- /path/to/binary
blood run bin_inspector.tui.main -- /path/to/binary

# Capture 4 headless Retina 2x Metal GPU screenshots
blood run -- --screenshot /tmp/shots /path/to/binary

# Capture 2 headless 24-bit truecolor ANSI TUI frames
blood run -- --tui-dump /tmp/tui-shots /path/to/binary

# Show CLI help
blood run -- --help
```

## Testing & Verification

```sh
blood check
blood lint
blood test
blood build -o /tmp/bin-inspector
```

## Keybindings (Shared Across GUI & TUI)

| Key | Action |
|---|---|
| Click Treemap / `0` | Drill into a section (filters symbols & seeks Hex Inspector) / Clear filter |
| `1` – `3` / `Tab` | Switch drill-down view: Symbols, Sections, DWARF & Deps |
| `j` / `k` / `↑` / `↓` | Navigate rows (`PgUp` / `PgDn` / `g` / `G` fast jump) |
| `s` | Cycle symbol sort: `Size ↓` / `Addr ↑` / `Name A-Z` |
| `[` / `]` | Page raw Hex + ASCII inspector `−256B` / `+256B` |
| `/` or `⌘P` | Fuzzy Symbol & Section Jump (`pkg/fuzzy`) |
| `t` / `T` / `p` | Cycle accent preset / Toggle Dark ↔ Light / Open Theme & Accent Studio |
| `<` / `>` / `{` / `}` | Resize vertical / horizontal splitters (or drag Liquid-Glass handles in GUI) |
| `r` / `?` / `Esc` / `q` | Reload binary / Help / Clear filter or close modal / Quit |
