# Blood Native PDF Viewer (`pdf-viewer`)

A standalone native macOS Metal desktop PDF viewer written in **Blood (`v0.0.25`)** combining:

1. **Anomaly's Darkline PDF Renderer & Editor** (`anomalyco/darkline` → `crates/ffi` → `libreader.dylib`, ABI `v52`, plus a tiny `reader-ops` C ABI shim `libdarkline_pdfa.dylib`, `MIT OR Apache-2.0`) wired via Blood's typed `extern service` FFI for zero-copy RGBA8 rasterization (`reader_render`, `READER_RENDER_DARK_PAGES`), Retina thumbnails, UTF-8 text extraction, outlines, full-document search, **live page editing** (`reader_edit_*`: merge, split/extract, rotate, reorder, duplicate, insert blank, delete, undo/redo, compress, save), **PDF/A-2b archival conversion & PDF/A standards audit** (`reader-ops::edit::pdfa` + `inspect::Inspector::standards`), and **PDF → CommonMark/GFM Markdown export** (`reader_export`).
2. **Blood's Pure `pkg/pdf`, `pkg/md` & `pkg/html` Engines** running side-by-side for structural PDF auditing (`check_doc`, `collect_pages`, `extract_all_text`) plus bidirectional **PDF ↔ Markdown & HTML5** conversion (Markdown → multi-page PDF with `/Outlines`, semantic HTML → Markdown/PDF, and PDF → standalone styled HTML5).
3. **Blood Native `pkg/ui` (Metal GPU)** with a **Clean Matte Dark** default theme (`ui.Glass.Flat`, crisp 1px hairlines, zero glass blur, `unified_toolbar: true` with `84pt` macOS traffic-light safe inset), native `pkg/ui/desktop` Open/Save dialogs (`Cmd+O` opens `.pdf`, `.md`, or `.html`; `Export .md` / `Export .html`), and an optional **Matte Light** theme.

> **Pre-alpha notice:** Blood (`v0.0.25`) is early pre-alpha software with no backward-compatibility guarantees before 1.0.

---

## Screenshots (Retina 2x Offscreen Metal Captures)

### Default Matte Dark Theme + Dual-Engine Structural Audit (Page 1)
![Matte Dark Default — Page 1 Cover & Architecture Diagram](assets/matte-dark-page1.png)

### Native Dark Pages Mode (`READER_RENDER_DARK_PAGES`) + Benchmarks Table (Page 2)
![Dark Pages Mode — Page 2 Benchmarks Table & Bar Chart](assets/dark-pages-page2.png)

### Cubic Bezier Vectors + Clickable Document Outline (Page 3)
![Vector Primitives & Outline Sidebar — Page 3](assets/vectors-outline-page3.png)

### Live Darkline + `pkg/pdf` Text Inspector (Page 4)
![Text Inspector & Formal Verification Summary — Page 4](assets/text-inspector-page4.png)

### Matte Light Chrome Theme (Page 2)
![Matte Light Theme — Page 2](assets/matte-light-page2.png)

### Live Markdown → PDF Conversion (`README.md` rendered directly as a 5-page PDF)
![Markdown to PDF Conversion — README.md](assets/markdown-to-pdf.png)

### Page Organizer, Merge/Split, Compression & PDF/A-2b Archival Tools (`Tools` Tab)
![Page Organizer & PDF/A-2b Standards Audit](assets/tools-panel-pdfa2b.png)

---

## Architecture

| File | Responsibility |
|---|---|
| [`package.blood`](package.blood) | Standalone Blood package manifest declaring `libreader` FFI symbols & link flags, `pdf`, `ui`, `ui.tokens`, `ui.desktop`, and `verify` test dep. |
| [`scripts/build_darkline_ffi.sh`](scripts/build_darkline_ffi.sh) | Reproducible setup script that clones `anomalyco/darkline` (into gitignored `.cache/darkline`), builds `crates/ffi` (`libreader.dylib`) and our tiny `reader-ops` PDF/A-2b shim ([`scripts/pdfa_shim.rs`](scripts/pdfa_shim.rs) → `libdarkline_pdfa.dylib`), installing both into gitignored `vendor/lib/`. |
| [`darkline.blood`](darkline.blood) | Safe Blood FFI wrappers (`extern service DarklineSys` + `PdfaSys`) binding rendering, text, outlines, search, export, live `EditSession` (`reader_edit_*`), and `reader-ops` PDF/A-2b conversion & standards checks. |
| [`ops.blood`](ops.blood) | Pure page-range parser (`"1-2,4"`), page-order helpers with `ensures` contracts, and high-level PDF merge, split/extract, rotate, compress, and PDF/A CLI report helpers. |
| [`convert.blood`](convert.blood) | Bidirectional **PDF ↔ Markdown & HTML5** converter: Darkline `EXPORT_MARKDOWN`, `pkg/md` + `pkg/html` HTML5 emitter, pure-Blood CommonMark/GFM → multi-page PDF 1.4 layout engine with `/Outlines`, and semantic HTML → Markdown/PDF parser. |
| [`sample_pdf.blood`](sample_pdf.blood) | Pure-Blood multi-page PDF 1.4 generator creating a built-in 4-page technical report (vector diagrams, tables, bar chart, cubic Bezier curves, multi-font text, `/Info`, `/Outlines`) so the app launches with real rendered content immediately. |
| [`inspector.blood`](inspector.blood) | Pure-Blood `pkg/pdf` structural analyzer producing `PdfDossier` metrics (`check_doc`, `collect_pages`, `extract_all_text`). |
| [`model.blood`](model.blood) | Pure viewer state, zoom/page clamping with `ensures` contracts, viewport scale calculations, and state reducer. |
| [`theme.blood`](theme.blood) | Clean Matte Dark default & Matte Light non-glass (`Glass.Flat`) palettes and typography helpers. |
| [`gui.blood`](gui.blood) | Native Metal `pkg/ui` window loop (`RunDriver`), GPU texture lifecycle (`upload_image` / `replace_image` / `release_image`), 3-pane layout, native `ui.desktop.open_files` dialog, and `--audit` / `--snap` headless Retina capture modes. |
| [`main.blood`](main.blood) | CLI entrypoint supporting GUI launch, `--inspect`, `--search`, `--audit`, `--snap`, and `--list-scenes`. |
| [`viewer_tests.blood`](viewer_tests.blood) | Unit tests, `pkg/verify` exhaustive BFS model checking + property tests, `@budget(max_heap_allocs: 0)` check, Darkline FFI pixel/text/outline/search integration test, and `ui.Tape` headless UI interaction test. |

---

## Setup & Usage

All commands are run from inside `pdf-viewer/`. Ensure `blood` (`$HOME/.blood/bin`) and Rust/Cargo (`>= 1.99.1`, verified on `rustc 1.100.1`) are on your `PATH`.

### 1. Build Darkline `libreader.dylib` (one-time local setup)

```sh
./scripts/build_darkline_ffi.sh
```

This builds `anomalyco/darkline`'s `crates/ffi` in release mode and installs `vendor/lib/libreader.dylib` (gitignored). To reuse an existing local Darkline checkout:

```sh
DARKLINE_SRC_DIR=/path/to/darkline ./scripts/build_darkline_ffi.sh
```

### 2. Run the Native GUI App

```sh
# Open immediately with the built-in 4-page technical report PDF
blood run

# Open any local PDF, Markdown (.md), or HTML (.html) file directly in the viewer
blood run -- /path/to/document.pdf
blood run -- README.md
blood run -- /path/to/page.html
```

### 3. PDF ↔ Markdown & HTML CLI Conversions, Inspection & Visual Audit

```sh
# Export PDF (or built-in sample) -> CommonMark + GFM Markdown / standalone HTML5
blood run -- --to-md /tmp/out.md
blood run -- --to-html /tmp/out.html /path/to/document.pdf

# Convert Markdown or semantic HTML -> multi-page PDF 1.4 (or omit -o to preview in GUI)
blood run -- --from-md README.md -o /tmp/readme.pdf
blood run -- --from-html /tmp/out.html -o /tmp/from-html.pdf
blood run -- --html-to-md /tmp/out.html -o /tmp/from-html.md

# Merge, split/extract, rotate, compress, and convert/check PDF/A-2b
blood run -- --merge a.pdf b.pdf -o /tmp/merged.pdf
blood run -- --split 1-2,4 -o /tmp/split.pdf /tmp/merged.pdf
blood run -- --rotate 90 --pages 1 -o /tmp/rotated.pdf
blood run -- --compress balanced -o /tmp/compressed.pdf /tmp/merged.pdf
blood run -- --to-pdfa /tmp/archive-pdfa2b.pdf
blood run -- --pdfa-check /tmp/archive-pdfa2b.pdf

# Dual-engine structural inspection (Blood pkg/pdf + Darkline ABI + PDF/A audit)
blood run -- --inspect
blood run -- --inspect /path/to/document.pdf

# Full-document search via Darkline reader_search()
blood run -- --search Darkline

# Capture all 7 headless Retina 2x GPU audit screenshots into /tmp/pdf-viewer-audit
blood build --release -o /tmp/pdf-viewer-release
/tmp/pdf-viewer-release --audit /tmp/pdf-viewer-audit

# Capture a single named scene
/tmp/pdf-viewer-release --list-scenes
/tmp/pdf-viewer-release --snap /tmp/out.png --scene dark-pages --size 1440x900
```

### Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| `←` / `↑` / `PageUp` | Previous page |
| `→` / `↓` / `PageDown` / `Space` | Next page |
| `Home` / `End` | First / Last page |
| `Cmd+O` | Open local `.pdf`, `.md`, or `.html` via native macOS file picker |
| `Cmd+S` / `Cmd+Z` / `Cmd+Shift+Z` | Save edited PDF As / Undo / Redo live Darkline edit session |
| `Cmd+Shift+M` / `Cmd+Shift+H` | Export open PDF to Markdown (`.md`) or HTML5 (`.html`) via native Save dialog |
| `Cmd++` / `+` / `Cmd+-` / `-` / `Cmd+0` | Zoom in / out (`50%..200%`) / reset to `100%` |
| `W` / `F` | Fit Width / Fit Page |
| `D` | Toggle Darkline **Dark Pages** (`READER_RENDER_DARK_PAGES`) |
| `T` / `I` | Toggle Pages thumbnail strip / Inspector sidebar |
| `1` / `2` / `3` / `4` | Switch Inspector tab (`Struct` / `Text` / `Outline` / `Tools`) |
| `M` | Toggle Matte Dark / Matte Light window chrome |
| `Cmd+Q` | Quit |

---

## Testing & Formal Verification

```sh
blood check
blood lint
blood test
```

The test suite (`14/14` passing, `0` lint findings) verifies:

- **Pure `pkg/pdf` structural inspection**: parses the built-in 4-page PDF 1.4 fixture (`19` objects, `4` streams, `906` words) via `check_doc`, `collect_pages`, and `extract_all_text`.
- **State reducer & contracts**: `clamp_zoom` (`50..=200`), `clamp_page` (`< page_count`), and pure page-order helpers (`order_after_delete`/`swap`/`duplicate`) with `ensures` postconditions and `@budget(max_heap_allocs: 0)` zero-heap verification.
- **`pkg/verify` exhaustive model checking**: explores the full reachable state space of navigation, zoom, dark-pages, and panel toggles to prove page bounds, zoom bounds, and display scale bounds (`0.25..=3.0`) across every reachable action sequence.
- **`pkg/verify` property testing**: 300 randomized trials checking viewport scale and clamping invariants across window sizes `600×420` to `2400×1600`.
- **Darkline FFI integration**: opens a real PDF through `libreader.dylib` (`ABI v52`), verifies page sizes (`612×792 pt`), renders both Light Paper and `READER_RENDER_DARK_PAGES` RGBA8 buffers (checking real ink pixels and dark-paper tone mapping), renders thumbnails, extracts UTF-8 text, decodes `/Outlines` bookmarks, and executes `reader_search`.
- **Live Editing, Merge, Split, Compress & PDF/A-2b**: verifies `EditSession` rotate (`612×792 → 792×612`), insert blank, undo/redo, delete, and `save_as`; merges two 4-page PDFs into 8 pages, extracts `"1-2,7-8"` into 4 pages, compresses via `reader_edit_reduce`, and converts to **PDF/A-2b** (`pdfa_claim: "none" → "2B"`, XMP present, sRGB ICC OutputIntent embedded).
- **Bidirectional PDF ↔ Markdown & HTML round-trips**: exports PDF → Markdown (`reader_export`) and PDF → standalone HTML5 (`<style>` verified), converts CommonMark/GFM Markdown → multi-page PDF with `/Outlines` verified by both `pkg/pdf` and Darkline, and converts semantic HTML → GFM Markdown & Darkline-renderable PDF.
- **Headless `pkg/ui` `ui.Tape` replay**: drives real keyboard shortcuts through `ui.Scene` + `ui.FakeShell` + `ui.OutlineText`.

---

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon macOS (`arm64`) with **Blood `v0.0.25`** (`store vintage #e480e909`), **Rust `1.100.1`** (`libreader.dylib` + `libdarkline_pdfa.dylib` built from `anomalyco/darkline`), using `/usr/bin/time -l`:

### Toolchain Commands

| Command | Wall Time | Max RSS | Peak Memory Footprint | Result |
|---|---:|---:|---:|---|
| `blood check` | `0.05 s` | `29.8 MiB` (`31,195,136 B`) | `14.5 MiB` (`15,204,712 B`) | `ok: check` |
| `blood lint` | `0.05 s` | `28.9 MiB` (`30,294,016 B`) | `14.6 MiB` (`15,270,248 B`) | `ok: 0 lint findings` |
| `blood test` (14 tests) | `3.54 s` | `1,144.4 MiB` (`1,199,964,160 B`) | `1,035.7 MiB` (`1,086,031,216 B`) | `14/14 passed` |
| `blood build --dev` | `1.59 s` | `395.2 MiB` (`414,351,360 B`) | `310.8 MiB` (`325,878,432 B`) | `ok` |
| `blood build --release` | `0.15 s` | `135.4 MiB` (`141,967,360 B`) | `118.4 MiB` (`124,191,176 B`) | `ok` |

### Executable & Shared Library Sizes

| Artifact | Size (Human) | Exact Bytes | Notes |
|---|---:|---:|---|
| `pdf-viewer` (`--release`) | **2.53 MiB** | `2,654,591 B` | Native macOS Metal GUI + `pkg/pdf` + `pkg/md` + `pkg/html` + Darkline FFI |
| `pdf-viewer` (`--dev`) | **10.37 MiB** | `10,873,867 B` | Unoptimized debug build |
| `vendor/lib/libreader.dylib` | **45.9 MiB** | `48,176,768 B` | Darkline `crates/ffi` release dylib (gitignored, built locally) |
| `vendor/lib/libdarkline_pdfa.dylib` | **14.96 MiB** | `15,682,720 B` | Darkline `reader-ops` PDF/A-2b & standards shim (gitignored, built locally) |

### Runtime Footprint & Render Latency (`--release`)

| Workload | Wall Time | Max RSS | Peak Memory Footprint | Notes |
|---|---:|---:|---:|---|
| `--inspect` (Darkline + `pkg/pdf` CLI audit) | `0.01 s` | `12.2 MiB` (`12,763,136 B`) | `4.5 MiB` (`4,735,456 B`) | Opens PDF in both engines, inspects 19 objects & 4 pages |
| `--snap` (Headless Retina 2x `2880×1800` PNG) | `0.13 s` | `111.5 MiB` (`116,932,608 B`) | `110.5 MiB` (`115,917,496 B`) | Renders 4 thumbnails + 1 full Retina page + Metal offscreen PNG |
| Single-page Retina 2x raster (`1159×1500 px`) | `1.8–5.0 ms` | — | — | Measured in-app around `reader_render` + Metal `replace_image` |
