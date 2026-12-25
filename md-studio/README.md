# md-studio

A standalone native macOS **Editorial Markdown + LaTeX + Mermaid Studio & Vector PDF Publisher** built in [Blood](https://github.com/anomalyco/blood), combining an **Editorial Paper & Ink** reading aesthetic (Georgia serif typography, quiet full-bleed macOS unified titlebar, zero dashboard clutter) with a live multiline `ui.SharedDocument` Markdown editor, real-time `pkg/math.tex` Knuth-style equation typesetting, vector `pkg/mermaid` diagram rendering, `pkg/syntax` code highlighting, `pkg/watch` file hot-reload, and a multi-page **Vector PDF 1.7 publisher** verified by `pkg/pdf`.

## Screenshots

### Split Editorial Workspace — Obsidian Ink Dark (`Terracotta`)
![Split mode in Obsidian Ink Dark with Outline rail, live multiline SharedDocument source editor, proportional scrollbars, draggable splitter, and live typeset preview with Euler-Lagrange and Gaussian TeX equations](assets/gui-split-dark.png)

### Warm Editorial Paper Reading Mode — Preview (`Forest Moss`)
![Preview reading mode in Warm Editorial Paper Light with Georgia serif typography, blockquotes, TeX equations, and quiet top titlebar](assets/gui-preview-light.png)

### Live Mermaid Sequence Diagram & Quorum Mathematics (`Cobalt Ink`)
![Split workspace rendering Raft quorum intersection and harmonic latency TeX equations alongside a crisp Retina vector Mermaid sequence diagram](assets/gui-mermaid-math.png)

### Paper & Ink Theme Studio (`Burgundy Plum`)
![Frosted Paper & Ink Theme Studio modal showing Paper Light / Ink Dark switcher and 6 curated letterpress ink accents over Cook-Torrance BRDF equations](assets/gui-theme-studio.png)

## Highlights

- **Pure-Blood Editorial Publishing Pipeline (`parser.blood`, `pdf_export.blood`, `samples.blood`)**:
  - **Markdown (`pkg/md`)**: Streaming CommonMark + GFM block and inline event parser (headings with source line tracking for TOC sync, paragraphs, blockquotes, ordered/unordered/task lists, horizontal rules, GFM tables with column alignments, and fenced code blocks).
  - **LaTeX Mathematics (`pkg/math.tex`)**: Genuine Knuth-style TeX box layout for both display (`$$...$$`, `` ```math ``) and inline (`$...$`) equations — fractions with horizontal rules, integrals, summations with upper/lower limits, square roots with radical lines, Greek letters, and subscripts/superscripts rendered directly at Retina 2x on Metal GPU and exported as vector rules + text in PDF.
  - **Mermaid Diagrams (`pkg/mermaid` + `pkg/svg` + `pkg/image`)**: Parses and lays out flowcharts, sequence diagrams, and state machines into `mermaid.Scene` vectors (rounded/capsule nodes, triangulated arrowheads, quadratic Bézier/dashed strokes, crisp CoreText labels) and standalone SVG 1.1 rasterizable via `pkg/svg` + `pkg/image` (`--export-svg OUT.png`).
  - **Syntax Highlighting (`pkg/syntax`)**: Line-by-line lexical highlighting for Blood, Rust, SQL, TypeScript, Python, and more inside fenced code blocks.
  - **Verified Multi-Page Vector PDF Publisher (`pkg/pdf`)**: Generates US Letter PDF 1.7 documents with editorial typography, running headers/footers, wrapped prose, tables, code blocks, TeX vector math, and Mermaid vector paths — then validates and canonicalizes every output through `pdf.parse_doc` + `pdf.check_doc` + `pdf.Writer` (`append_doc_pages` + `finish_pdf`).
- **Interactive Editorial macOS GUI (`gui_app.blood`, `state.blood`, `model.blood`)**:
  - **Real Multiline Source Editor (`v.editor_in_styled` + `ui.SharedDocument`)**: Type, insert newlines/tabs, navigate with arrow keys, undo/redo (`⌘Z` / `⇧⌘Z`), and save (`⌘S`) with instantaneous live re-parsing of Markdown, LaTeX, and Mermaid on every edit.
  - **Live External File Hot-Reload (`pkg/watch`)**: Opening a `.md` file (`blood run -- path/to/doc.md`) attaches a native macOS FSEvents watcher (`watch.Watch`) to hot-reload external edits cleanly into the live studio.
  - **Editorial Paper & Ink Design**: Defaults to Warm Editorial Paper Light (`#FAF8F3`) + Obsidian Ink Dark (`#171614`) with **6 curated letterpress accents** (**Terracotta**, **Cobalt Ink**, **Forest Moss**, **Warm Ochre**, **Burgundy Plum**, **Graphite Slate**), full-bleed macOS unified titlebar (`SurfaceMode.Standard { unified_toolbar: true }` + `84pt` left traffic-light inset), toggleable Library/Outline rail, `Split` / `Preview` / `Source` view modes, draggable vertical splitter, and sleek proportional vertical scrollbars on both source and preview panes.
  - **3 Built-in Technical Essays**: *Zero-Copy Systems & Variational Calculus*, *Raft Consensus & State Machine Replication*, and *Physically Based Rendering & Microfacet BRDFs*.
- **Formal Verification & Tests (`verify_tests.blood`)**:
  - Exhaustive BFS state-space exploration (`Spec.explore`, 108 reachable workspace states, deadlock-free) + Tarjan SCC temporal liveness (`Spec.liveness`: every open modal eventually closes) + real-reducer conformance (`Spec.conform` replaying every edge against `md_studio.state.reduce`) + fail-first mutation gate (`verify.breaks`) + 80-trial `verify.property` PBT over randomized Markdown/LaTeX/Mermaid documents + `@budget(max_heap_allocs: 0)` hot-path check + real multi-page `%PDF-`/`%%EOF` + `pkg/pdf` text extraction validation + `pkg/svg` RGBA8 rasterization test + `pkg/watch` `TempDir` test + headless `ui.FakeShell` live-typing GUI test.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, `blood 0.0.23`, release builds optimized by default):

### Toolchain & Test Loop Times

| Command | Time | Notes |
|---|---|---|
| `blood check` (warm) | **87.1 ms** | Full type, ownership, linear resource, and effect check |
| `blood lint` | **78.6 ms** | **0 findings** across all 8 modules |
| `blood test` (all 8 tests, uncached `BLOOD_NO_VERDICT_CACHE=1`) | **4.70 s** | BFS + Tarjan liveness + real-reducer conformance + mutation gate + 80 PBT trials + zero-alloc budget + PDF validation + SVG raster + `pkg/watch` + `FakeShell` GUI |

### Build Times & Executable Sizes

| Target Entrypoint | Profile | Build Time | Executable Size | Contents |
|---|---|---|---|---|
| `md_studio.main` | Release (`blood build`) | **3.01 s** | **4.25 MiB** (`4,454,890 B`) | Metal GPU GUI + `md` + `math.tex` + `mermaid` + `svg` + `pdf` + `watch` + `syntax` + `image` |
| `md_studio.main` | Dev (`blood build --dev`) | **2.45 s** | **12.15 MiB** (`12,742,874 B`) | Unoptimized `-O0` debug build |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint |
|---|---|---|---|
| CLI `--help` startup | **90 ms** | **4.72 MiB** (`4,947,968 B`) | **1.70 MiB** (`1,786,216 B`) |
| `--export-pdf` (3-page vector PDF 1.7 + full `pkg/pdf` validation) | **30 ms** | **7.16 MiB** (`7,503,872 B`) | **2.05 MiB** (`2,146,664 B`) |
| `--export-svg` (Mermaid → SVG → `pkg/svg` RGBA8 → `pkg/image` PNG) | **20 ms** | **10.69 MiB** (`11,206,656 B`) | **5.45 MiB** (`5,718,400 B`) |
| `--screenshot` (4× Retina 2x 2760×1720 Metal GPU PNG captures) | **350 ms** | **88.86 MiB** (`93,175,808 B`) | **80.45 MiB** (`84,361,936 B`) |

> **Note on GPU memory:** The headless Retina 2x Metal surface allocates `2760×1720` BGRA framebuffers + Metal textures + PNG encoding buffers, accounting for the ~80 MiB peak footprint during screenshot capture, while pure-CPU PDF publishing runs in **30 ms** with just **2.05 MiB** peak memory footprint.

## Running

Run commands from inside `md-studio/`:

```sh
# Launch native macOS Editorial Studio (built-in essays)
blood run

# Open and live-watch an external Markdown file via pkg/watch
blood run -- /path/to/notes.md

# Publish a multi-page vector PDF (verified by pkg/pdf)
blood run -- --export-pdf /tmp/output.pdf
blood run -- --export-pdf /tmp/notes.pdf /path/to/notes.md

# Rasterize the first Mermaid diagram via pkg/mermaid + pkg/svg + pkg/image
blood run -- --export-svg /tmp/diagram.png

# Capture all 4 Retina 2x Metal GPU screenshots
blood run -- --screenshot assets

# Show CLI help
blood run -- --help
```

## Testing & Verification

```sh
blood check
blood lint
blood test
blood build -o /tmp/md-studio
```

## Keybindings

| Key | Action |
|---|---|
| Click Source | Focus live multiline `SharedDocument` editor (`Esc` to unfocus) |
| `⌘Z` / `⇧⌘Z` | Undo / Redo inside Markdown source buffer |
| `⌘S` / `⌘E` | Save watched `.md` file / Export verified vector PDF |
| `1` / `2` / `3` | Switch built-in showcase essays |
| `v` / `V` | Cycle View Mode (`Split` · `Preview` · `Source`) |
| `o` | Toggle Library & Outline rail |
| `j` / `k` / `↑` / `↓` | Scroll preview blocks (or mouse wheel / drag scrollbar) |
| `<` / `>` | Resize source/preview split (or drag vertical splitter bar) |
| `T` / `t` / `p` | Toggle Paper Light ↔ Ink Dark / Cycle accent / Open Paper & Ink Studio |
| `?` / `Esc` | Toggle keyboard shortcut reference / Close modal or unfocus editor |
