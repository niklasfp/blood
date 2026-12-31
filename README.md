# Blood Experiments

A sandbox repository for testing, evaluating, and building **11 standalone native macOS & terminal apps** in the [Blood](https://github.com/anomalyco/blood) programming language (all updated and verified on **`0.0.28`**, `macos-arm64`).

Every app is **100% standalone** and pairs its own UI architecture with `pkg/verify` formal verification (BFS model checking, Tarjan SCC liveness, reducer conformance, mutation gates, property tests, and `@budget(max_heap_allocs: 0)` zero-alloc proofs).

> [!NOTE]
> **Experimental sandbox — not all apps are fully functional or production-ready.**
> These prototypes were built to explore Blood's pre-alpha APIs on macOS (`macos-arm64`). All 11 apps compile, lint cleanly, and pass their test suites on Blood **`0.0.28`**, but several rely on simulated backends, CPU rendering, macOS-only FFI, or extra native build steps — see the **Note** on each app below before trying them.

## App Gallery

Click any preview or title to open that app's full README, screenshots, and measured performance report.

<table>
  <tr>
    <td width="50%" valign="top">
      <a href="ui-gallery/README.md"><img src="ui-gallery/assets/01_overview_dark_glass.png" alt="Blood UI + TUI Gallery" width="100%" /></a><br />
      <strong><a href="ui-gallery/README.md">ui-gallery/</a></strong> · <code>Blood 0.0.28</code> · <code>GUI + TUI</code><br />
      <sub>31-story Hybrid GPU + TUI widget, theme &amp; <code>58/128</code> <code>pkg/*</code> showcase gallery (incl. <code>text.font</code>, <code>mcp</code>, <code>parquet</code>, <code>WheelEase</code>, <code>ui.Alert</code>) with Live Twin &amp; drift notifier.<br />
      <em>Note:</em> Interactive component &amp; API showcase rather than an end-user app.</sub>
    </td>
    <td width="50%" valign="top">
      <a href="mcp-inspector/README.md"><img src="mcp-inspector/assets/01-session-tools-dark.png" alt="MCP Inspector" width="100%" /></a><br />
      <strong><a href="mcp-inspector/README.md">mcp-inspector/</a></strong> · <code>Blood 0.0.28</code> · <code>MCP 2026-07-28 + AWS-LC</code><br />
      <sub>Native Metal GUI + 24-bit TUI MCP <code>2026-07-28</code> protocol debugger exercising all 10 <code>pkg/mcp/*</code> packages + cross-platform <code>crypto.awslc</code> &amp; <code>tls.awslc</code>.<br />
      <em>Note:</em> Drives in-memory conformance pairs, OAuth 2.1 discovery, AWS-LC webhook HMAC/TLS 1.3 probes, and live <code>--stdio-probe</code> subprocesses; crypto/TLS packages are pre-alpha/unaudited.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="pdf-viewer/README.md"><img src="pdf-viewer/assets/matte-dark-page1.png" alt="Blood Native PDF Viewer" width="100%" /></a><br />
      <strong><a href="pdf-viewer/README.md">pdf-viewer/</a></strong> · <code>Blood 0.0.28</code> · <code>Darkline FFI</code><br />
      <sub>Native Metal PDF viewer, editor &amp; PDF/A-2b converter via Darkline FFI + pure <code>pkg/pdf</code>, native <code>ui.Alert</code> sheets &amp; PDF↔MD/HTML5.<br />
      <em>Note:</em> Requires Rust and running <code>./scripts/build_darkline_ffi.sh</code> first to build <code>libreader.dylib</code> &amp; <code>libdarkline_pdfa.dylib</code>.</sub>
    </td>
    <td width="50%" valign="top">
      <a href="git-browser/README.md"><img src="git-browser/assets/gui-split-diff.png" alt="Git Browser IDE" width="100%" /></a><br />
      <strong><a href="git-browser/README.md">git-browser/</a></strong> · <code>Blood 0.0.28</code> · <code>GUI + TUI</code><br />
      <sub>Frosted macOS Liquid-Glass Git IDE &amp; 24-bit TUI powered by <code>pkg/git</code>, <code>pkg/diff</code>, native <code>ui.Alert</code> confirmations &amp; syntax highlighting.<br />
      <em>Note:</em> Local Git workflows only — no push/pull/fetch, rebase, conflict resolution, or hunk-level staging.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="shader-studio/README.md"><img src="shader-studio/assets/gui-wgsl-aurora.png" alt="Shader Studio" width="100%" /></a><br />
      <strong><a href="shader-studio/README.md">shader-studio/</a></strong> · <code>Blood 0.0.28</code> · <code>WGSL + OpenPBR</code><br />
      <sub>Viewport-first WGSL shader editor, 20 OpenPBR 3D material spheres, fBm Noise Lab, <code>image.crop</code>/<code>resample_region</code> &amp; Bradford-adapted <code>.cube</code> LUTs.<br />
      <em>Note:</em> Evaluates WGSL/PBR/noise frames on the CPU and uploads RGBA textures rather than running native GPU compute/fragment shaders.</sub>
    </td>
    <td width="50%" valign="top">
      <a href="sql-workbench/README.md"><img src="sql-workbench/assets/gui-export-parquet.png" alt="SQL Workbench" width="100%" /></a><br />
      <strong><a href="sql-workbench/README.md">sql-workbench/</a></strong> · <code>Blood 0.0.28</code> · <code>GUI + TUI</code><br />
      <sub>TablePlus-style SQLite 3, Apache Parquet (writer + metadata/stats round-trip) &amp; CSV IDE with live SQL editor, <code>bsqlite.export_bytes</code> &amp; exact decimals.<br />
      <em>Note:</em> Runs real SQLite + CSV/TSV queries and exports real <code>.parquet</code> &amp; <code>.sqlite</code> files (Parquet files are metadata/stats inspected, not SQL-queryable); no-arg launch seeds a demo DB in <code>/tmp</code>.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="synth-daw/README.md"><img src="synth-daw/assets/gui-sequencer-dark.png" alt="Synth DAW Groovebox" width="100%" /></a><br />
      <strong><a href="synth-daw/README.md">synth-daw/</a></strong> · <code>Blood 0.0.28</code> · <code>48 kHz CoreAudio</code><br />
      <sub>Hardware-style 8-channel groovebox + TUI with live 48 kHz macOS CoreAudio, <code>WarmSubOsc</code> + <code>HybridDrumRack</code>, OLED FFT scope &amp; FLAC export.<br />
      <em>Note:</em> Live audio uses macOS CoreAudio C FFI only (no Linux/Windows audio backend) and is a fixed 16-step pattern groovebox.</sub>
    </td>
    <td width="50%" valign="top">
      <a href="chaos-gateway/README.md"><img src="chaos-gateway/assets/gui-cockpit-dark.png" alt="Chaos Gateway NOC" width="100%" /></a><br />
      <strong><a href="chaos-gateway/README.md">chaos-gateway/</a></strong> · <code>Blood 0.0.28</code> · <code>HTTP/1.1 + TLS 1.3</code><br />
      <sub>Matte-Obsidian SRE NOC wallboard + live HTTP/1.1 &amp; optional <code>tls.awslc</code> TLS 1.3 server (<code>--serve</code>), TinyLFU cache, OTLP standard resource/histograms &amp; OpenMetrics.<br />
      <em>Note:</em> Upstream backends/faults are simulated in-process (not proxying external services), and <code>tls.awslc</code> is unaudited pre-alpha.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="md-studio/README.md"><img src="md-studio/assets/gui-split-dark.png" alt="Markdown Studio" width="100%" /></a><br />
      <strong><a href="md-studio/README.md">md-studio/</a></strong> · <code>Blood 0.0.28</code> · <code>TeX + Mermaid + Font + PDF</code><br />
      <sub>Editorial Paper &amp; Ink Markdown studio with <code>SharedDocument</code> + <code>LengthLimit</code> editor, Knuth TeX, Mermaid &amp; <code>pkg/text/font</code>-measured PDF 1.7 export.<br />
      <em>Note:</em> PDF export uses <code>text.font</code> advance metrics with ASCII/Latin-1 glyph fallbacks and files are opened via CLI path rather than a file-open dialog.</sub>
    </td>
    <td width="50%" valign="top">
      <a href="bin-inspector/README.md"><img src="bin-inspector/assets/gui-treemap-dark.png" alt="Binary Inspector" width="100%" /></a><br />
      <strong><a href="bin-inspector/README.md">bin-inspector/</a></strong> · <code>Blood 0.0.28</code> · <code>GUI + TUI</code><br />
      <sub>Instruments-style Mach-O/ELF/DWARF binary profiler with click-to-drill squarified treemap, <code>binfmt.exports_dynamic_symbols</code> &amp; ARM64 hex view.<br />
      <em>Note:</em> Inspects real headers, symbols, DWARF lines &amp; raw hex/ASCII without an instruction disassembler; no-arg launch shows a synthetic demo Mach-O profile.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="term-mux/README.md"><img src="term-mux/assets/gui-multipane-dark.png" alt="Terminal Multiplexer" width="100%" /></a><br />
      <strong><a href="term-mux/README.md">term-mux/</a></strong> · <code>Blood 0.0.28</code> · <code>PTY + Lua 5.1</code><br />
      <sub>Frameless interactive <code>/bin/zsh</code> PTY multiplexer with binary split-tree &amp; sandboxed Lua 5.1 scripting (<code>caps: []</code>).<br />
      <em>Note:</em> Early PTY prototype — no scrollback search, copy/paste polish, or detach/reattach session daemon.</sub>
    </td>
    <td width="50%" valign="top"></td>
  </tr>
</table>

## Benchmark Summary

Measured on Apple Silicon (`macos-arm64`, Blood `0.0.28` release builds):

| Experiment | Blood Pin | Tests & Lint | Release Size (`0.0.28`) | Peak RSS (CLI / GPU Audit) |
|---|---:|---:|---:|---|
| [`ui-gallery/`](ui-gallery/README.md) | `0.0.28` | `13/13` · `0` | **13.94 MiB** dual | `13.80 MiB` 10× TUI · `113.95 MiB` 23× Retina |
| [`mcp-inspector/`](mcp-inspector/README.md) | `0.0.28` | `13/13` · `0` | **6.41 MiB** dual | `15.42 MiB` `--selftest` · `95.70 MiB` 5× Retina |
| [`pdf-viewer/`](pdf-viewer/README.md) | `0.0.28` | `15/15` · `0` | **2.63 MiB** (+FFI) | `12.2 MiB` `--inspect` · `111.5 MiB` Retina |
| [`git-browser/`](git-browser/README.md) | `0.0.28` | `18/18` · `0` | **3.67 MiB** dual | `4.83 MiB` CLI · `100.7 MiB` Retina |
| [`shader-studio/`](shader-studio/README.md) | `0.0.28` | `12/12` · `0` | **2.43 MiB** | `9.98 MiB` `--export` · `91.3 MiB` 5× Retina |
| [`sql-workbench/`](sql-workbench/README.md) | `0.0.28` | `12/12` · `0` | **7.79 MiB** dual | `10.31 MiB` Parquet · `102.39 MiB` 5× Retina |
| [`synth-daw/`](synth-daw/README.md) | `0.0.28` | `12/12` · `0` | **2.56 MiB** dual | `8.05 MiB` FLAC · `88.0 MiB` 4× Retina |
| [`chaos-gateway/`](chaos-gateway/README.md) | `0.0.28` | `12/12` · `0` | **5.82 MiB** dual+TLS | `6.36 MiB` `--sim` · `80.50 MiB` 4× Retina |
| [`md-studio/`](md-studio/README.md) | `0.0.28` | `10/10` · `0` | **4.23 MiB** | `6.92 MiB` PDF · `80.5 MiB` 4× Retina |
| [`bin-inspector/`](bin-inspector/README.md) | `0.0.28` | `11/11` · `0` | **2.89 MiB** dual | `5.50 MiB` `--inspect` · `87.4 MiB` 4× Retina |
| [`term-mux/`](term-mux/README.md) | `0.0.28` | `8/8` · `0` | **3.40 MiB** | `6.28 MiB` `--lua` · `87.2 MiB` 4× Retina |

**Total across all 11 standalone experiments:** **136 / 136 tests passing**, **0 lint findings**, **zero shared workspace coupling**.

## Repository Architecture

Every experiment lives in its own top-level folder and is **completely standalone** (its own `package.blood`, `package.lock`, tests, `assets/` screenshots, and `README.md` — no root `workspace.blood` and no cross-experiment coupling).

## Getting Started

Ensure Blood is on your `PATH`:

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood --version
```

Run any experiment from inside its directory:

```sh
cd ui-gallery && blood run --release           # 31-story Hybrid GPU + TUI Gallery (or -- --tui)
cd mcp-inspector && blood run --release        # MCP 2026-07-28 Protocol Debugger + AWS-LC (or -- --tui)
cd pdf-viewer && blood run                     # Native Metal PDF viewer, editor & PDF/A-2b converter
cd synth-daw && blood run                      # Live 48 kHz macOS CoreAudio groovebox
cd chaos-gateway && blood run -- --serve 8080  # Live HTTP/1.1 gateway server
cd term-mux && blood run                       # Live interactive /bin/zsh PTY + Lua 5.1 mux
cd md-studio && blood run                      # Live Markdown + LaTeX + Mermaid + PDF studio
cd sql-workbench && blood run                  # Live multiline SQLite + Parquet + CSV IDE
cd shader-studio && blood run                  # Live WGSL + OpenPBR 3D + Noise studio
cd bin-inspector && blood run                  # Live Mach-O/ELF Treemap + Hex profiler
cd git-browser && blood run                    # Live Git IDE (or -- --tui for terminal UI)
```

Run the finish gate inside any experiment directory:

```sh
blood check && blood lint && blood test && blood build
```

## Updating Blood

```sh
blood update
```
