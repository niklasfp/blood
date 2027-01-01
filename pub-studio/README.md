# Blood Pub Studio (`pub-studio`)

A standalone **dual-mode (Native Desktop GUI + Terminal TUI + Pure-Blood CLI)** Digital Publishing & E-Book Studio built in [Blood `v0.0.30`](https://github.com/anomalyco/blood), showcasing Blood `v0.0.29`–`v0.0.30`'s pure digital publishing stack (`pkg/epub`, `pkg/html`, `pkg/xml`, `pkg/bibtex`, `pkg/pdf`) alongside the modern desktop `pkg/ui` and `pkg/tui` toolkits.

![Reader Tab & Live html.Tree Flat-Arena DOM Inspector in Editorial Light](assets/reader-light.png)

## What It Showcases & Tests

1. **`pkg/epub` (`caps: []` pure Blood)**
   - Ships an authored 4-chapter technical book (*"Systems Engineering in Blood — A Field Manual"*) and supports opening real external `.epub` archives from disk (`pub-studio book.epub` or `--inspect <file.epub>`).
   - **Deterministic EPUB 3 builder (`epub.encode`)**: compiles the selected chapter range plus an auto-generated Bibliography chapter into a deterministic `.epub` archive, immediately re-opens it via `epub.Book.open(...)` to verify round-trip integrity (manifest items, spine order, byte lengths, metadata, OPF resource), and exports to disk (`--export-epub` or GUI **Export EPUB**).
2. **`pkg/html` (`v0.0.29` flat-arena DOM)**
   - Parses chapter XHTML via `html.parse` into `html.Tree` (`Tree.nodes`, `Tree.children`, `Tree.attr`, `Tree.find_first`, `Tree.title`, `Tree.text_content`).
   - Renders structured editorial typography (headings, prose, accented blockquotes, lists, code blocks, `<a href>` link pills) in **both** the Desktop GUI Reader and Terminal TUI Reader — paired with a live **Flat-Arena DOM Tree Inspector**.
3. **`pkg/xml` (`v0.0.29` streaming validating `xml.Writer`)**
   - Authors & validates live pretty-printed **OPF 3.0** package documents and Bibliography XHTML via `xml.Writer` (`declaration`, `element`, `attr`, `text_element`, `empty_element`, `finish`).
   - Exercises and verifies **rollback-on-error safety** (`DuplicateAttr`, `InvalidName`, `InvalidComment` leave buffer & element depth intact so subsequent valid writes still succeed).
4. **`pkg/bibtex` (`caps: []`)**
   - Parses a 7-entry scholarly BibTeX database via `bibtex.parse` + `Entry.get` (`author`, `title`, `year`, `journal`/`booktitle`/`publisher`/`institution`, `doi`).
   - Displays searchable citation cards with one-click **`Insert [key]`** into the active chapter's XHTML, triggering instant EPUB/HTML/PDF recompilation.
5. **`pkg/pdf` (`v0.0.29` pure-Blood zero-FFI)**
   - Emits a multi-page **PDF 1.7** book preview in pure Blood (base-14 Type1 fonts, `/Info`, hierarchical `/Outlines` with `/Dest` page targets, `/MediaBox` + `/CropBox`, byte-exact classic `xref` table) with **zero FFI**.
   - Immediately verifies the generated PDF (or any external PDF via `--inspect-pdf <file.pdf>`) using `pdf.parse_doc`, `pdf.check_doc`, `pdf.collect_pages`, `pdf.read_info`, `pdf.read_outlines`, `pdf.page_box`, `pdf.extract_all_text`, plus live page-range subsetting via `pdf.Writer` + `pdf.parse_page_spec` + `pdf.append_doc_pages` + `pdf.finish_pdf`.
6. **Blood `v0.0.29`–`v0.0.30` Desktop `pkg/ui` & `pkg/tui`**
   - Unified multiline **`ui.View.editor`** (`ui.EditorSpec` + `ui.SharedDocument.apply_change` / `.line_count()` / `.rev()`) for live XHTML authoring with immediate round-trip preview.
   - **`ui.kit.NumberInput`** (`ui.kit.number_field` + `ui.kit.number_scrub`) for live typography controls (Body Size `pt`, Leading `%`, Margin `pt`) with preview/commit/revert semantics.
   - **`ui.kit.range_slider`** (`ui.kit.RangeSliderSpec`) for selecting the active chapter export range (driving both EPUB spine compilation and `pdf.Writer` range slicing).
   - **`ui.View.cursor`** (`ui.PointerCursor.Pointer`, `.Text`, `.ResizeEW`) and native macOS window chrome (`ui.SurfaceMode.Standard { unified_toolbar: true }`, `sh.set_traffic_light_inset(.Some(ui.TrafficLightInset { start: 14.0, top: 14.0 }))`, `sh.titlebar_insets()` with `84.0pt` headless fallback).
   - Dual themes (**Editorial Light** & **Obsidian Dark**), interactive Terminal TUI (`--tui`), headless TUI snapshots (`--tui-snap`), and headless Retina 2x GPU auditing (`--list-scenes`, `--snap`, `--audit`).

## Screenshots (Retina 2x Headless GPU Audit)

### Live `ui.View.editor` (`SharedDocument`) & Instant Round-Trip Preview (Obsidian Dark)
![Live XHTML Editor and Round-Trip Preview in Obsidian Dark](assets/editor-dark.png)

### BibTeX Bibliography Cards (`pkg/bibtex`) & Validated OPF 3.0 XML (`xml.Writer`)
![BibTeX Citations and Live OPF 3.0 XML Inspector in Editorial Light](assets/bibliography-xml.png)

### Pure-Blood Zero-FFI `pkg/pdf` Inspector (`/Info`, `/Outlines`, `page_box`, `pdf.Writer` Slice)
![Pure-Blood PDF 1.7 Inspector in Obsidian Dark](assets/pdf-inspector.png)

### Responsive Narrow Viewport Audit (`1024×720`, Obsidian Dark)
![Narrow 1024x720 Reader Audit in Obsidian Dark](assets/narrow-reader-1024.png)

## Architecture

| File | Responsibility |
|---|---|
| [`package.blood`](package.blood) | Standalone package manifest (`epub`, `bibtex`, `html`, `xml`, `pdf`, `ui`, `ui.doc`, `ui.authority`, `ui.tokens`, `ui.desktop`, `tui`, `terminal`, test-only `verify`) |
| [`model.blood`](model.blood) | Shared state, messages, snapshot types, `requires`/`ensures`-contracted typography & range clamping, `@budget(max_heap_allocs: 0)` scanners |
| [`publishing.blood`](publishing.blood) | Sample manuscript, `bibtex.parse`, `xml.Writer` OPF/XHTML + rollback check, `epub.encode`/`Book.open`, `html.parse` DOM extractor, pure-Blood PDF 1.7 generator & `pkg/pdf` inspector |
| [`gui_theme.blood`](gui_theme.blood) | Editorial Light & Obsidian Dark design tokens |
| [`gui_app.blood`](gui_app.blood) | Native macOS `pkg/ui` Studio (`View.editor`, `NumberInput`, `range_slider`, `PointerCursor`, traffic-light safe inset) & Retina 2x `--snap`/`--audit` runner |
| [`tui_app.blood`](tui_app.blood) | Interactive `--tui` terminal app & `--tui-snap` headless snapshot renderer |
| [`main.blood`](main.blood) | Dual-mode CLI dispatcher (`GUI`, `--tui`, `--tui-snap`, `--audit`, `--snap`, `--inspect`, `--inspect-pdf`, `--export-epub`, `--export-pdf`, `--coverage`) |
| [`verify_tests.blood`](verify_tests.blood) | 11 tests: unit round-trips, `xml.Writer` rollback safety, `FakeShell` + `ui.Tape`, headless `tui.Runtime`, `pkg/verify` exhaustive state-space exploration, and `@budget(max_heap_allocs: 0)` checks |

## How to Build, Run & Test

Run all commands from inside `pub-studio/` (with `$HOME/.blood/bin` on `PATH`):

```sh
export PATH="$HOME/.blood/bin:$PATH"
cd pub-studio

# Finish gate: type-check, lint, test, and build release binary
blood check
blood lint
blood test
blood build -o /tmp/pub-studio-release

# Launch native Desktop GUI (built-in sample book or external .epub)
/tmp/pub-studio-release
/tmp/pub-studio-release path/to/book.epub

# Launch interactive Terminal TUI
/tmp/pub-studio-release --tui

# Pure-Blood CLI export & inspection (zero FFI)
/tmp/pub-studio-release --export-epub /tmp/manual.epub
/tmp/pub-studio-release --inspect /tmp/manual.epub
/tmp/pub-studio-release --export-pdf /tmp/manual.pdf
/tmp/pub-studio-release --inspect-pdf /tmp/manual.pdf
/tmp/pub-studio-release --coverage

# Headless Retina 2x GPU & TUI visual audits
/tmp/pub-studio-release --list-scenes
/tmp/pub-studio-release --audit /tmp/pub-studio-audit
/tmp/pub-studio-release --snap /tmp/custom.png --scene editor-dark --theme light --size 1280x800
/tmp/pub-studio-release --tui-snap /tmp/pub-studio-tui
```

## Verification Summary

All **11/11** tests pass with **0 lint findings** (`blood check && blood lint && blood test`):

- **EPUB 3 round-trip & determinism (2 tests)**: verifies byte-for-byte deterministic `epub.encode`, `epub.Book.open` manifest/spine integrity, external `.epub` loading, and chapter-range filtering.
- **Flat-arena `html.Tree` DOM extraction (1 test)**: verifies `html.parse`, `Tree.find_first("body")`, `Tree.attr("href")`, headings, blockquotes, lists, and code blocks.
- **Validating `xml.Writer` + rollback safety (1 test)**: verifies OPF 3.0 serialization and proves `DuplicateAttr`, `InvalidName`, and `InvalidComment` fail without mutating buffer length or element depth.
- **BibTeX parsing & citation insertion (1 test)**: verifies `bibtex.parse` + `Entry.get` across all 7 entries and live chapter injection.
- **Pure-Blood PDF 1.7 round-trip (1 test)**: verifies generated 6-page PDF via `pdf.parse_doc`, `pdf.check_doc`, `pdf.read_info`, `pdf.read_outlines`, `pdf.page_box`, `pdf.extract_all_text`, and `pdf.Writer` + `append_doc_pages` range slicing.
- **Desktop UI controls & headless `FakeShell` + `ui.Tape` (2 tests)**: verifies `NumberInput` preview/commit/revert, `range_slider` clamping, `scene.rect_of`, `SharedDocument` line count, and multi-tab layout.
- **Headless TUI (`pkg/tui`) (1 test)**: renders all 4 tabs via `tui.Runtime` and asserts captured terminal frames.
- **Formal model checking (`pkg/verify`) (1 test)**: exhaustive state-space exploration (`verify.Spec.explore` with `deadlock: true`) proving tab bounds, chapter bounds, typography bounds (`11..=24 pt`), and export-range invariants (`1 <= start <= end <= N`) across every reachable state.
- **Zero-allocation budget (`@budget(max_heap_allocs: 0)`) (1 test)**: proves `clamp_font_size`, `clamp_line_height`, `clamp_margin`, `normalize_chapter_range`, `count_xhtml_words`, and `count_lines_zero_alloc` perform **0** heap allocations.

## Build Times, Memory Usage & Executable Size Report

Measured locally on Apple Silicon macOS with Blood `0.0.30 (#76630ce8)` using `/usr/bin/time -p` and `/usr/bin/time -l`:

| Metric / Command | Wall Time | Peak RSS / Size | Notes |
|---|---:|---:|---|
| `blood check` | `0.07 s` | — | Incremental store check (`ok: check`) |
| `blood lint` | `0.07 s` | — | `0` warnings, `0` advice (`ok: 0 lint findings`) |
| `blood test` (11 tests) | `2.72 s` | — | Unit + `FakeShell`/`ui.Tape` + `tui` + `verify.Spec.explore` + `@budget(0)` |
| `blood build` (Release) | `0.74 s` | **3.21 MiB** (`3,365,263 B`) | Full native Metal/AppKit GUI + TUI + EPUB/HTML/XML/BibTeX/PDF binary |
| `blood build --dev` | `2.90 s` | **7.31 MiB** (`7,664,939 B`) | Unoptimized dev build with debug symbols |
| `--export-epub` (`/usr/bin/time -l`) | `0.01 s` | **6.33 MiB** max RSS (`2.50 MiB` footprint) | Compiles & verifies 5-chapter EPUB 3 (6,068 B) + 6-page PDF 1.7 preview |
| `--inspect-pdf` (`/usr/bin/time -l`) | `<0.01 s` | **5.41 MiB** max RSS (`2.00 MiB` footprint) | Pure-Blood PDF 1.7 check + `/Info` + `/Outlines` + `page_box` + `pdf.Writer` slice |
| `--tui-snap` (4 frames, `/usr/bin/time -l`) | `0.04 s` | **6.94 MiB** max RSS (`2.78 MiB` footprint) | 4× headless `118×34` truecolor TUI frames |
| `--audit` (5 Retina 2x PNGs, `/usr/bin/time -l`) | `0.39 s` | **72.77 MiB** max RSS (`77.02 MiB` footprint) | 5× offscreen Retina 2x GPU frames (`reader-light`, `editor-dark`, `bibliography-xml`, `pdf-inspector`, `narrow-reader-1024`) |
