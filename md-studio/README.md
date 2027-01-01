# md-studio

A standalone native macOS **Editorial Markdown + LaTeX + Mermaid + BibTeX Studio & Vector PDF / EPUB 3 Publisher** built in [Blood](https://github.com/anomalyco/blood) (`v0.0.30`), combining an **Editorial Paper & Ink** reading aesthetic (Georgia serif typography, dynamic full-bleed macOS unified titlebar via `Window.set_traffic_light_inset` + `Window.titlebar_insets()`, declarative `ui.PointerCursor` shapes, zero dashboard clutter) with a live multiline `ui.SharedDocument` Markdown editor, real-time `pkg/math.tex` Knuth-style equation typesetting, vector `pkg/mermaid` diagram rendering, `pkg/syntax` code highlighting, `pkg/bibtex` live bibliography inspection, `pkg/watch` file hot-reload, a pure-Blood **EPUB 3 exporter** (`pkg/epub`), and a multi-page **Vector PDF 1.7 publisher** verified by `pkg/pdf`.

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

- **Pure-Blood Editorial Publishing Pipeline (`parser.blood`, `pdf_export.blood`, `epub_export.blood`, `samples.blood`)**:
  - **Markdown (`pkg/md`)**: Streaming CommonMark + GFM block and inline event parser (headings with source line tracking for TOC sync, paragraphs, blockquotes, ordered/unordered/task lists, horizontal rules, GFM tables with column alignments, and fenced code blocks).
  - **LaTeX Mathematics (`pkg/math.tex`)**: Genuine Knuth-style TeX box layout for both display (`$$...$$`, `` ```math ``) and inline (`$...$`) equations — fractions with horizontal rules, integrals, summations with upper/lower limits, square roots with radical lines, Greek letters, and subscripts/superscripts rendered directly at Retina 2x on Metal GPU and exported as vector rules + text in PDF.
  - **Mermaid Diagrams (`pkg/mermaid` + `pkg/svg` + `pkg/image`)**: Parses and lays out flowcharts, sequence diagrams, and state machines into `mermaid.Scene` vectors (rounded/capsule nodes, triangulated arrowheads, quadratic Bézier/dashed strokes, crisp CoreText labels) and standalone SVG 1.1 rasterizable via `pkg/svg` + `pkg/image` (`--export-svg OUT.png`).
  - **Syntax Highlighting (`pkg/syntax`)**: Line-by-line lexical highlighting for Blood, Rust, SQL, TypeScript, Python, and more inside fenced code blocks.
  - **Pure-Blood BibTeX Bibliography Inspector (`pkg/bibtex`, `caps: []`)**: Parses embedded ```` ```bibtex ```` / ```` ```bib ```` fenced blocks via `bibtex.parse` + `Entry.get`, surfacing parsed citations (key, entry type, author, title, venue, year) both in a formatted Preview bibliography card and in the live left Outline rail `REFERENCES` section.
  - **Pure-Blood EPUB 3 Publisher (`pkg/epub`, `caps: []`)**: Splits the active document into chapter-structured XHTML 1.1 with editorial CSS, embedded Mermaid SVGs, and formatted BibTeX citations, encodes a deterministic EPUB 3 archive via `epub.encode`, and validates every output with `epub.Book.open` (available via the toolbar **EPUB 3** button, `⇧⌘E`, or `--export-epub OUT.epub [FILE.md]`).
  - **Verified Multi-Page Vector PDF Publisher (`pkg/pdf`)**: Generates US Letter PDF 1.7 documents with editorial typography, running headers/footers, wrapped prose, tables, code blocks, bibliographies, TeX vector math, and Mermaid vector paths — then validates and canonicalizes every output through `pdf.parse_doc` + `pdf.check_doc` + `pdf.Writer` (`append_doc_pages` + `finish_pdf`).
- **Interactive Editorial macOS GUI (`gui_app.blood`, `state.blood`, `model.blood`)**:
  - **Native macOS `v0.0.30` Desktop Polish**: Custom `sh.set_traffic_light_inset(.Some(ui.TrafficLightInset { start: 14.0, top: 14.0 }))` with dynamic `sh.titlebar_insets()` clearance (falling back to `84pt` on macOS Headless) and declarative `ui.View.cursor(...)` pointer shapes (`.Pointer` on toolbar buttons, tabs, and outline rows; `.Text` on the source editor; `.ResizeEW` on the draggable split divider).
  - **Real Multiline Source Editor (`ui.SharedDocument` + line-numbered syntax view)**: Type, click-to-place-caret with visible 2pt accent cursor bar, insert newlines/tabs, navigate with arrow keys, undo/redo (`⌘Z` / `⇧⌘Z`), bidirectional Outline↔Source↔Preview sync, smooth trackpad wheel accumulators, and save (`⌘S`) with instantaneous live re-parsing of Markdown, LaTeX, Mermaid, and BibTeX on every edit.
  - **Live External File Hot-Reload (`pkg/watch`)**: Opening a `.md` file (`blood run -- path/to/doc.md`) attaches a native macOS FSEvents watcher (`watch.Watch`) to hot-reload external edits cleanly into the live studio.
  - **Editorial Paper & Ink Design**: Defaults to Warm Editorial Paper Light (`#FAF8F3`) + Obsidian Ink Dark (`#171614`) with **6 curated letterpress accents** (**Terracotta**, **Cobalt Ink**, **Forest Moss**, **Warm Ochre**, **Burgundy Plum**, **Graphite Slate**), toggleable Library/Outline/References rail, `Split` / `Preview` / `Source` view modes, draggable vertical splitter, and sleek proportional vertical scrollbars on both source and preview panes.
  - **3 Built-in Technical Essays**: *Zero-Copy Systems & Variational Calculus* (with Knuth & Lanczos BibTeX refs), *Raft Consensus & State Machine Replication* (with Ongaro & Ousterhout BibTeX ref), and *Physically Based Rendering & Microfacet BRDFs*.
- **Formal Verification & Tests (`verify_tests.blood`)**:
  - **15/15 passing tests** covering: exhaustive BFS state-space exploration (`Spec.explore`, 108 reachable workspace states, deadlock-free) + Tarjan SCC temporal liveness (`Spec.liveness`) + real-reducer conformance (`Spec.conform`) + fail-first mutation gate (`verify.breaks`) + 80-trial `verify.property` PBT + `@budget(max_heap_allocs: 0)` hot-path check + multi-page `%PDF-`/`%%EOF` + `pkg/pdf` text extraction validation + `pkg/svg` RGBA8 rasterization + `pkg/watch` `TempDir` test + `pkg/text/font` SFNT metrics + `ui.doc.LengthLimit` grapheme bounds + bidirectional Outline↔Source↔Preview sync + `ui.Scene` click/type/wheel editor test + `pkg/epub` encode/open round-trip + `pkg/bibtex` parser tests + `ui.PointerCursor` `.Pointer`/`.Text`/`.ResizeEW` verification.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, **`blood 0.0.30`**, store vintage `#0a10e4f8`, release builds optimized by default):

### Toolchain & Test Loop Times (`/usr/bin/time -l`)

| Command | Wall Time | Max RSS | Peak Memory Footprint | Notes |
|---|---:|---:|---:|---|
| `blood check` (warm) | **0.21 s** | **29.9 MiB** (`31,391,744 B`) | **18.2 MiB** (`19,071,336 B`) | Full type, ownership, linear resource, and effect check |
| `blood lint` | **0.10 s** | **29.8 MiB** (`31,293,440 B`) | **18.7 MiB** (`19,579,264 B`) | **0 findings** across all 9 modules |
| `blood test` (all 15 tests, uncached) | **6.12 s** | **931.7 MiB** (`977,010,688 B`) | **948.4 MiB** (`994,477,280 B`) | 15/15 passed (`BLOOD_NO_VERDICT_CACHE=1`) |

### Build Times & Executable Sizes

| Target Entrypoint | Profile | Build Time | Executable Size | Contents |
|---|---|---:|---:|---|
| `md_studio.main` | Release (`blood build --release`) | **0.27 s** (warm) | **4.31 MiB** (`4,524,030 B`) | Metal GPU GUI + `md` + `math.tex` + `mermaid` + `svg` + `pdf` + `epub` + `bibtex` + `watch` + `syntax` + `image` |
| `md_studio.main` | Dev (`blood build --dev`) | **15.49 s** (cold) | **13.39 MiB** (`14,044,058 B`) | Unoptimized `-O0` debug build |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint |
|---|---:|---:|---:|
| CLI `--help` startup | **10 ms** | **4.59 MiB** (`4,816,896 B`) | **1.72 MiB** (`1,802,600 B`) |
| `--export-pdf` (3-page vector PDF 1.7 + full `pkg/pdf` validation) | **40 ms** | **6.55 MiB** (`6,864,896 B`) | **2.06 MiB** (`2,163,048 B`) |
| `--export-epub` (6-chapter EPUB 3 archive + `epub.Book.open` validation) | **30 ms** | **7.09 MiB** (`7,438,336 B`) | **2.56 MiB** (`2,687,360 B`) |
| `--export-svg` (Mermaid → SVG → `pkg/svg` RGBA8 → `pkg/image` PNG) | **20 ms** | **10.06 MiB** (`10,551,296 B`) | **5.48 MiB** (`5,751,168 B`) |
| `--audit` / `--screenshot` (4× Retina 2x `2760×1720` Metal GPU PNG captures) | **640 ms** | **91.87 MiB** (`96,337,920 B`) | **78.70 MiB** (`82,526,952 B`) |

> **Note on GPU memory:** The headless Retina 2x Metal surface allocates `2760×1720` BGRA framebuffers + Metal textures + PNG encoding buffers (~79 MiB peak footprint during screenshot capture), while pure-CPU PDF and EPUB 3 publishing complete in **30–40 ms** with **2.1–2.6 MiB** peak memory footprint.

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

# Publish a pure-Blood EPUB 3 archive (verified by pkg/epub)
blood run -- --export-epub /tmp/output.epub
blood run -- --export-epub /tmp/notes.epub /path/to/notes.md

# Rasterize the first Mermaid diagram via pkg/mermaid + pkg/svg + pkg/image
blood run -- --export-svg /tmp/diagram.png

# Capture all 4 Retina 2x Metal GPU audit screenshots
blood run -- --audit /tmp/md-studio-audit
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
| `⌘S` / `⌘E` / `⇧⌘E` | Save watched `.md` file / Export vector PDF / Export pure-Blood EPUB 3 |
| `1` / `2` / `3` | Switch built-in showcase essays |
| `v` / `V` | Cycle View Mode (`Split` · `Preview` · `Source`) |
| `o` | Toggle Library & Outline rail |
| `j` / `k` / `↑` / `↓` | Scroll preview blocks (or mouse wheel / drag scrollbar) |
| `<` / `>` | Resize source/preview split (or drag vertical splitter bar) |
| `T` / `t` / `p` | Toggle Paper Light ↔ Ink Dark / Cycle accent / Open Paper & Ink Studio |
| `?` / `Esc` | Toggle keyboard shortcut reference / Close modal or unfocus editor |
