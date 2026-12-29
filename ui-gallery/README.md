# Blood UI + TUI Gallery (`ui-gallery`)

A standalone **Hybrid GUI & TUI Control, Layout, Theme & Renderer Gallery** built in [Blood](https://github.com/anomalyco/blood) (`0.0.26`), combining three design philosophies in one single-binary package:

- **Atlas** (WinUI 3 Gallery lineage): Categorized 29-story catalog sidebar (Overview, Controls, System & Renderers, and `pkg/*` Packages), full-bleed macOS unified toolbar (`unified_toolbar: true`, `84pt` left traffic-light safe inset with live `84pt` overlay guide), live per-story **Property Inspector**, syntax-colored Blood API **Code** view (`pkg/syntax`), interaction **States** matrix, and live zero-alloc **WCAG 2.1 Contrast** audit (`ui.tokens.contrast_ratio`).
- **Bench** (egui Widget Gallery lineage): Live **Specimen Wall** overview page where global Environment & Renderer dials (`Dark` / `Light` / `Neutral` / `Hi-Con`, 6 accents, `ui.Glass` `Flat` / `Surface` / `Pill`, `GlassRim` prism/glow/sheen, `CornerShape`, `Shadow`, `MotionPref`, `Clock` speed `0x..2x`, `Vibrancy`, `RTL`) transform every widget simultaneously, plus a **4-way `ColorDepth` Degradation Ladder** (`Truecolor` / `256-Color` / `ANSI-16` / `Mono`) in the TUI.
- **Duet** (GPUI Storybook + Textual lineage): Live **Twin (GPU + TUI)** stage mode that runs the real off-screen `pkg/tui` + `pkg/terminal` runtime (`tui.Runtime.render_with_canvas`) and renders its actual cell grid—quantized through the selected `ColorDepth` and `Glyphs` (`Octant` / `Block` / `Ascii`)—directly inside the native Metal GPU window alongside its GPU counterpart, plus `⌘K` / `/` fuzzy command palette jump (`pkg/fuzzy`).

---

## Screenshots (Retina 2x Headless Metal GPU)

### 1. Specimen Wall — Default Matte Dark & Light Matte
![Specimen Wall Matte Dark](assets/01_overview_dark_glass.png)
![Specimen Wall Light Matte](assets/02_overview_light.png)

### 2. Duet Twin Stage — Live `pkg/tui` Runtime Inside Native Metal GUI
![Duet Live Twin GPU + TUI Stage](assets/05_duet_twin_gpu_tui.png)

### 3. Renderer & Liquid Glass Optics Lab (`ui.Glass.Pill`, Prism, Frost & 5 CornerShapes)
![Liquid Glass and CornerShape Renderer Lab](assets/04_glass_renderer.png)

### 4. Buttons Story with `84pt` macOS Traffic-Light Safe-Inset Guide
![Buttons Story and 84pt Inset Guide](assets/03_buttons_84pt_guide.png)

### 5. Interactive Layouts & CSS-Style `GridTrack` Sandbox
![Layouts and GridTrack Sandbox](assets/06_layouts_grid.png)

### 6. GPU Vector Canvas (`ui.canvas.Ctx` Tris, Rings, Arcs, Pulse & Waveforms)
![GPU Vector Canvas Graphics](assets/07_canvas_graphics.png)

### 7. Frosted `⌘K` Fuzzy Command Palette & Native `pkg/ui/desktop` Host
![Command Palette Fuzzy Jump](assets/08_command_palette.png)
![Window SurfaceModes and Native Desktop Host](assets/10_window_desktop.png)

### 8. Blood `pkg/*` Interactive Showcases (11 Stories Covering 52 First-Party Packages)
![Markdown, Mermaid+SVG & Math.TeX](assets/10_pkg_markdown_mermaid.png)
![Procedural Noise, OpenPBR Materials, OKLCH Color & Image16/TGA/TIFF](assets/11_pkg_noise_materials.png)
![Regex DFA, Fuzzy Ranking & Syntax Lexer](assets/12_pkg_regex_fuzzy.png)
![TOML, YAML, CSV, SemVer & Exact Decimal](assets/13_pkg_formats_semver.png)
![Dijkstra Graph, K-Means, Bloom/HLL & Rate Limit](assets/14_pkg_graph_kmeans.png)
![Sandboxed Lua 5.1, In-Memory SQLite 3, LZ4 & Brotli](assets/15_pkg_lua_sqlite_lz4.png)
![Multi-Lane VT100 Terminal Emulator & ANSI Scanner](assets/16_pkg_vt_terminal_lanes.png)
![HTML5 Entities, Streaming XML 1.0, JSON-RPC 2.0, CBOR & MsgPack](assets/17_pkg_html_xml_wire.png)
![Audio PCM Synthesizer, CPU WGSL Shaders & SMPTE Timeline](assets/18_pkg_audio_wgsl_shader.png)
![Merkle Inclusion Proofs, IPv4 CIDR Trie, Roaring Bitmaps, Cache & Line Diff](assets/19_pkg_merkle_trie_diff.png)
![PDF 1.7 Builder/Extractor, ZIP Archives, U256 & Exact Rational](assets/20_pkg_pdf_zip_bignum.png)

### 9. Standalone Full-Screen TUI (`--tui`, 4-Way `ColorDepth` Ladder, VT100 Lanes & Subcell Canvas)
```text
 BLOOD GALLERY › Specimen Wall (overview/wall)                       [t:Dark]   [d:24b]   [g:Octant]   [b:Rounded]
 ╭──────────────────────╮ Specimen Wall — Live 4x4 specimen wall, global Glass/Clock…  ╭──────────────────────────╮
 │ CATALOG (18)         │ BENCH · 4-WAY COLORDEPTH LADDER (click to switch)            │ ENVIRONMENT              │
 │  ▸ Specimen Wall     │ ╔═════════════╗ ╭────────────╮ ╭────────────╮ ╭────────────╮ │  Theme:  Dark            │
 │    Buttons           │ ║ Truecolor * ║ │ 256-Color  │ │ ANSI-16    │ │ Mono       │ │  Accent: Cobalt          │
 │    Toggles & Choices │ ║ OK WRN ERR  ║ │ OK WRN ERR │ │ OK WRN ERR │ │ OK WRN ERR │ │  Depth:  Truecolor       │
 │    Inputs & Sliders  │ ║ ███████▍░░░ ║ │ ██████▊░░░ │ │ ██████▊░░░ │ │ ██████▊░░░ │ │  Glyphs: Octant          │
 │    Menus & Popovers  │ ║ Body · Qui… ║ │ Body · Qu… │ │ Body · Qu… │ │ Body · Qu… │ │  Border: Rounded         │
 │    Tabs & Accordions │ ╚═════════════╝ ╰────────────╯ ╰────────────╯ ╰────────────╯ │  [━━●] Undercurl         │
 │    Display & Media   │ ╭────────────────────────────╮ ╭───────────────────────────╮ │ ──────────────────────── │
 │    Progress & Number │ │ ⠸ Subcell Canvas (Octant)  │ │ Live Specimens            │ │ QUICK TWEAKS             │
 │    Surfaces & Feedba │ │ ▂▄▆▆███▆▄▂                 │ │  Deploy   [●] On          │ │  Progress +10%           │
 │    Tables & Lists    │ │ ███████████▆▂           ▂▄ │ │ Progress 68% · Odometer…  │ │  Meter +12%              │
 │    Layouts & Sizing  │ │ ██████████████▆▄▂▂▂▂▂▄▆███ │ │ █████████████████░░░░░░░░ │ │  Odometer +137           │
 │    Tokens & Themes   │ │ ██████████████████████████ │ │                           │ │  Reset Defaults          │
 │    Typography & SGR  │ ╰────────────────────────────╯ ╰───────────────────────────╯ │ TELEMETRY                │
 │    Motion & Springs  │                                                              │ Nodes: 103  ANSI: 12719B │
 ╰──────────────────────╯                                                              ╰──────────────────────────╯
 Ready · 18 interactive stories · ⌘K palette                                               Blood 0.0.23 · Truecolor
 j/k Story  / Palette  d Depth  g Glyphs  b Border  t Theme  i Inspector  q Quit
```

---

## What It Tests & Showcases (29 Interactive Stories)

- **Overview:** `Specimen Wall` (12 live interactive tiles + global Glass/Accent/Clock dials + TUI 4-depth ladder)
- **Controls (`pkg/ui/kit` & `pkg/tui/kit`):**
  - `Buttons` (`kit.button`, `kit.icon_button`, `tui.View.button` across `Primary`/`Secondary`/`Ghost`/`Danger` × `Sm`/`Md`/`Lg`)
  - `Toggles & Choices` (`kit.switch`, `kit.switch_compact`, tri-state `kit.checkbox`, `kit.radio_group`, `kit.segments`)
  - `Inputs & Sliders` (`kit.slider`, `v.field`, native `v.platform_field_with_hint`, multiline `ui.SharedDocument` `v.editor_in_styled`, `tui.input_box`)
  - `Menus & Popovers` (`kit.select`, structured `kit.menu_with` + `kit.menu`, `kit.popover` with `PopoverSide`, plus `0.0.26` native **`ui.View.on_right_click`** context surface & `describe_label`)
  - `Tabs & Accordions` (`kit.tabs` `Underline`/`Pill`, `kit.accordion` `Single`/`Multiple`, `tui.kit.tabs`)
  - `Display & Media` (all 6 `BadgeTone`s, `kit.kbd`, `kit.avatar_initials`/`avatar_image`, SF `v.system_symbol` weights `0..3`, uploaded GPU RGBA `v.image`)
  - `Progress & Numbers` (`kit.progress_bar`, threshold `kit.meter`, `kit.spinner`, spring `kit.rolling_number` `Odometer`, custom `kit.skeleton` + `kit.skeleton_lines`, `tui.kit.spinner_glyph`)
  - `Surfaces & Feedback` (all 4 `CardTone`s, `kit.callout`, `kit.empty_state`, `kit.divider_v`, `kit.tooltip_with`, live `ToastQueue` `kit.toast_stack`, `kit.dialog`, `kit.drawer`, `tui.kit.modal`, `tui.kit.confirm_dialog`)
  - `Tables & Lists` (sortable/selectable `tui.kit.table`, virtualized GUI `v.list` `ui.ListAt`, virtualized TUI `tui.VList`)
- **System, Layouts & Renderers:**
  - `Layouts & Sizing` (live `row`/`col`/`grid` `GridTrack` `Fixed`/`Fr`/`stack`, `Align`, `Justify`, `gap`, `pad`, `Overscroll.Stretch`)
  - `Tokens & Themes` (`ThemePreset`s, 6 accents, `Tone` ladder, `Ink` roles, zero-alloc WCAG 2.1 `contrast_ratio`)
  - `Typography & SGR` (all 7 `ui.Font` faces, `size_pt`, `TextAlign`, `TextTrim.Cap`, all 7 terminal `ATTR_*` SGR flags)
  - `Motion & Springs` (all 12 `ui.motion` tokens, live `v.spring` puck, analytical spring curve plot, `MotionPref`, `Clock` scale)
  - `Renderer & Glass` (`ui.Glass` `Flat`/`Surface`/`Pill`, `GlassRim` prism/glow/sheen, `vibrancy`, `frost`, `Gradient`, all 5 `CornerShape`s, `shadow_blur`, `scale`/`rotation`/`opacity`)
  - `Canvas & Subcell` (`ui.canvas.Ctx` vertex-colored tris, rings, arcs, pulse, harmonic wave + `terminal.put_octant`/`put_eighth_v`/ASCII subcell plots)
  - `Terminal & Borders` (all 9 `tui.Border` styles + 4-way `std.sys.ColorDepth` degradation ladder + `Glyphs` + `0.0.26` **`tui.View.link_span`** OSC 8 clickable hyperlinks)
  - `Window & Desktop` (`SurfaceMode` overview, `84pt` macOS traffic-light safe-inset visualizer, `0.0.26` **`ui.ALL_HOST_CAPS` (19 caps incl. `HostCap.QuadFrost`)**, native `pkg/ui/desktop` Open/Save dialogs, Dock badge & OS notifications, live GPU & TUI counters)
- **Packages (`pkg/*` — 11 Live Showcases, 52/119 First-Party Packages Covered):**
  - `Markdown & Diagrams` (`pkg/md` GFM event stream + ANSI, `pkg/mermaid` + `pkg/svg` live 2x GPU rasterization, `pkg/math.tex` Knuth TeX layout)
  - `Noise, Materials & Image16` (`pkg/noise` Perlin fBm / Simplex / Worley / Ridged GPU textures, `pkg/materials` OpenPBR catalog + `eval_recipe`, `pkg/color` OKLCH → sRGB → Linear → Display P3, plus `0.0.26` **`pkg/image` `Image16` + TGA RLE + 16-bit Deflate TIFF** round-trip verification)
  - `Regex, Fuzzy & Syntax` (`pkg/regex` Flat DFA/Teddy/PikeVM extraction, `pkg/fuzzy` smart ranking bars, `pkg/syntax` Blood lexer token breakdown)
  - `TOML, YAML, CSV & SemVer` (`pkg/toml`, `pkg/yaml`, `pkg/csv` live parsers, `pkg/semver` constraint evaluator, `pkg/decimal` exact 96-bit financial math)
  - `Graph, Sketch & K-Means` (`pkg/graph` Dijkstra shortest-path canvas, `pkg/kmeans` 2D Lloyd clustering canvas, `pkg/sketch` Bloom Filter + HyperLogLog, `pkg/ratelimit` token bucket)
  - `Lua 5.1, SQLite & Brotli` (sandboxed `pkg/lua` with `caps: []`, in-memory `pkg/bsqlite` SQLite 3 queries + query plan, and live **`pkg/lz4` vs `0.0.26` `pkg/brotli` (q6)** compression comparison + verified round-trips)
  - `VT100 Panes & ANSI` (1–3 parallel headless `pkg/vt` VT500 terminal emulator lanes with 24-bit SGR/OSC titles/box-drawing + live `pkg/ansi` escape sequence parser & byte-ratio analyzer)
  - `HTML, XML, RPC & Wire` (WHATWG §13.2.5 `pkg/html` entity decoding & XSS escaping + `md.to_html_with`, streaming `pkg/xml` 1.0 scanner, and `pkg/jsonrpc` vs `pkg/cbor` vs `pkg/msgpack` wire-size benchmark)
  - `Audio, WGSL & Timeline` (live `pkg/audio` `PolyBlepOsc` / `FmVoice` PCM synth oscilloscope + WAV16 verification, CPU-rendered `pkg/shader` WGSL fragment textures uploaded live to Metal, and `pkg/timeline` SMPTE 24/30/60fps + NTSC + Hann shutter timing)
  - `Merkle, Trie, Diff & Cache` (RFC 6962 `pkg/merkle` SHA-256 inclusion proofs — explicitly labeled pre-alpha/unaudited, `pkg/trie` IPv4 CIDR LPM routing, `pkg/bitmap` Roaring set algebra, `pkg/cache` LRU vs TinyLFU eviction, and `pkg/diff` Myers unified line diff + patch round-trip)
  - `PDF 1.7, ZIP & BigNum` (live `pkg/pdf` 1.7 multi-page document generation + `pdf.parse_doc`/`pdf.Writer`/`extract_all_text`, `pkg/zip` Stored/Deflated archive builder with CRC32 round-trip verification, `pkg/uint` 256-bit arithmetic, and `pkg/rational` exact GCD-reduced fractions)

---

## How to Run & Test

```sh
export PATH="$HOME/.blood/bin:$PATH"
cd ui-gallery

# Launch native Metal GPU GUI (default)
blood run --release

# Launch full-screen Terminal UI (24-bit / 256 / 16 / Mono)
blood run --release -- --tui

# Jump directly to a specific story in GUI or TUI
blood run --release -- --story system/glass
blood run --release -- --tui --story system/terminal

# Headless Retina 2x GPU visual audit (20 PNGs) & TUI snapshots (8 frames)
blood run --release -- --list-scenes
blood run --release -- --audit /tmp/ui-gallery-audit
blood run --release -- --tui-snap /tmp/ui-gallery-tui

# Check Blood release updates & API drift (read-only; never auto-updates)
blood run --release -- --check-updates
blood run --release -- --coverage
./scripts/sync_blood.sh --check
./scripts/sync_blood.sh --check --notify   # OS notification if update or drift found

# Full verification finish gate
blood check && blood lint && blood test && blood build --release
```

---

## Staying Up to Date with Blood Releases (Notify-Before-Update)

`ui-gallery` includes built-in release & API drift detection that **always notifies and asks before upgrading** (never auto-updates the toolchain or lockfile):

- **In-app button & CLI (`--check-updates`):** Runs read-only `blood update --check` (with optional desktop notification via `pkg/ui/desktop` inside **Window & Desktop**).
- **Coverage report (`--coverage`):** Lists all 29 stories, every `ui.kit` (25/25) and `tui.kit` (4/4) module, and all covered `pkg/*` packages.
- **Sync & drift script ([`scripts/sync_blood.sh`](scripts/sync_blood.sh)):**
  - `./scripts/sync_blood.sh --check` — checks installed vs. latest Blood version and compares `ui.kit` / `tui.kit` / `pkg/*` registries against `ui-gallery` (`0` drift = up to date; exits `2` when an update or API drift is detected).
  - `./scripts/sync_blood.sh --check --notify` — same read-only check plus native macOS (`osascript`) / Linux (`notify-send`) notification when an update or new widget/package is available.
  - `./scripts/sync_blood.sh --apply` — explicit opt-in upgrade (`blood update` + `blood pkg update`) only after you decide to proceed.
  - `./scripts/sync_blood.sh --verify` — runs the full finish gate (`check`, `lint`, `test`, `build`, `--audit`, `--tui-snap`).
- **Playbook & Agent Skill:** See [`UPDATING.md`](UPDATING.md) and the repository skill [`.agents/skills/blood-gallery-sync/SKILL.md`](../.agents/skills/blood-gallery-sync/SKILL.md).

---

## Formal Verification & Automated Tests (`10/10` Passing)

- **BFS Model Checking (`pkg/verify`):** Exhaustive exploration over `1,000+` reachable gallery FSM states checking safety invariants (`story_ix < 29`, `tab_ix < 5`, `toasts_len <= 4`) and deadlock freedom.
- **Tarjan SCC Temporal Liveness:** Proves every open modal (`CommandPalette`, `DemoDialog`, etc.) eventually returns to `ModalClosed` under weak fairness.
- **Real-Reducer Conformance:** Replays verified transitions directly against `ui_gallery.state.reduce`.
- **Fail-First Mutation Gate:** Confirms the formal model catches a planted `story_ix` out-of-bounds bug.
- **Property-Based Testing (`verify.property`):** 120 randomized action sequences proving story index round-tripping, knob clamping, and bounded toast queue capacity.
- **Zero-Alloc Proof (`@budget(max_heap_allocs: 0)`):** Verifies zero heap allocations for all 29 story indices and WCAG 2.1 `ui.tokens.contrast_ratio`.
- **Headless GUI `ui.Tape`, TUI `TestApp`, `ui.desktop.Host.Memory` & `pkg/*` Integration Tests:** Drives `ui.Scene` + `FakeShell` + `OutlineText` + Live Twin off-screen capture, verifies all 11 `pkg/*` showcases in both GUI & TUI plus procedural Mermaid/Noise/WGSL RGBA rasterization, and verifies native desktop notifications & dock badges headlessly.
- **Blood `0.0.26` Feature Suite:** Verifies `ui.ALL_HOST_CAPS` (`19` caps incl. `HostCap.QuadFrost`), `pkg/brotli` q6 round-trip, `pkg/image` `Image16` + TGA-RLE + 16-bit Deflate TIFF round-trip, `ui.View.on_right_click` Menus target, and `tui.View.link_span` OSC 8 rendering.

---

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, `blood 0.0.26`, 56 verified dependencies, 29 stories):

| Metric | Measured Result |
|---|---|
| `blood check` | **2.19 s** (cold after 0.0.26 upgrade) · `ok: check` |
| `blood lint` | **1.58 s** · **0 lint findings** |
| `blood test` (all 10 tests incl. BFS + SCC + conformance + `ui.Tape` + `TestApp` + `ui.desktop` + all 11 `pkg/*` + `0.0.26` suite) | **22.58 s** · **10/10 passed** |
| `blood build --dev` | **16.93 s** |
| `blood build --release` | **18.01 s** (ThinLTO across 56 verified deps) |
| **Dev Executable Size** (`--dev`) | **29.57 MiB** (`31,003,035 bytes`) |
| **Release Executable Size** (`--release`, dual Metal GUI + TUI + `ui.desktop` + 52 first-party `pkg/*` libs) | **13.07 MiB** (`13,709,919 bytes`) |
| **20× Retina 2x Headless GPU Audit** (`--audit`, `/usr/bin/time -l`) | **15.53 s** wall · **115.64 MiB** peak RSS (`121,257,984 B`) · **108.63 MiB** peak memory footprint (`113,902,384 B`) |
| **8× Headless TUI Snapshots** (`--tui-snap`, `/usr/bin/time -l`) | **0.08 s** wall · **12.86 MiB** peak RSS (`13,484,032 B`) · **2.59 MiB** peak memory footprint (`2,720,128 B`) |
