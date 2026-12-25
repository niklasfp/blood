# synth-daw

A standalone dual-frontend **8-Track Synth & Step-Sequencer Mini-DAW with Lossless FLAC Export** built in [Blood](https://github.com/anomalyco/blood), pairing a **native Metal GPU desktop GUI** (`pkg/ui`) and a **full-screen 24-bit truecolor Terminal Tracker** (`pkg/tui`) over a single shared Elm/TEA core and deterministic pure-Blood DSP synthesizer (`pkg/audio` + `pkg/flac` + `pkg/motion`).

## Screenshots

### Native Metal GPU GUI (`--screenshot`, Retina 2x)

#### Synthwave Drive — Dark Obsidian + Electric Indigo
![8x16 Neon Liquid-Glass Step-Sequencer Matrix in Dark Obsidian + Electric Indigo showing Synthwave Drive, per-track VU meters, live vector GPU oscilloscope, 24-band FFT spectrum, and Ladder Filter rack](assets/gui-sequencer-dark.png)

#### Acid Techno — Dark Obsidian + Blood Crimson
![Acid Techno preset with Blood Crimson accent, high-resonance 1650 Hz 4-pole ladder filter sweep visibly shaping the 24-band FFT spectrum and fiery oscilloscope trace](assets/gui-crimson-acid.png)

#### Ambient Glass — Light Porcelain Glass + Mint Emerald
![Light Porcelain Glass theme with Mint Emerald accent running Ambient Glass preset, crisp high-contrast synth rack readouts, and shimmering Lydian waveform](assets/gui-light-emerald.png)

#### Frosted Liquid-Glass Theme & Accent Studio (`t` / `T` / `p`)
![Frosted macOS Liquid Glass Theme & Accent Studio modal (frost: 0.82) with Dark/Light switcher and 6 live accent presets over Synthwave Drive](assets/gui-theme-studio.png)

### Terminal Tracker UI (`--tui`, captured via 24-bit truecolor `--tui-dump`)

#### TUI Tracker — Dark Obsidian + Electric Indigo (Synthwave Drive)
![Full-screen 24-bit truecolor Terminal Tracker in Dark mode with 8x16 beat-grouped step matrix, per-track VU meters, live Unicode oscilloscope, and 24-band vertical FFT spectrum](assets/tui-tracker.png)

#### TUI Tracker — Light Mode + Mint Emerald (Ambient Glass)
![Full-screen 24-bit truecolor Terminal Tracker in Light mode with Mint Emerald accent running Ambient Glass](assets/tui-light.png)

## Highlights

- **Shared 8-Track Pure-Blood DSP & Sequencer Core (`model.blood`, `dsp.blood`, `state.blood`)**:
  - **8×16 step-sequencer matrix** across 8 synthesized voices (**Kick**, **Snare**, **Hi-Hat**, **Clap**, **Acid Bass**, **Lead**, **Pad**, **Arp**) with **3 built-in musical presets** (*Synthwave Drive*, *Acid Techno*, *Ambient Glass*), tempo (`60..200` BPM), MPC swing (`50..72%` via `audio.Groove.mpc`), per-track gain/pan/mute/solo, and master filter cutoff (`180..14000 Hz`), resonance (`0..92%`), space reverb (`0..80%`), and tape drive (`0..100%`).
  - **Zero-allocation inner synth kernel (`@budget(max_heap_allocs: 0)`)**: `SynthEngine.step_sample` runs all 8 voices (`audio.PolyBlepOsc`, 4-pole ZDF `audio.LadderFilter`, Andrew Simper `audio.CytomicSvf`, `audio.fast_sin01`, `audio.equal_power_pan`, `audio.tanh7` soft-clip ceiling) strictly on the stack with **zero heap allocations** and samples guaranteed finite in `[-1.0, 1.0]`.
  - **Real DSP telemetry & spectrum analysis**: Extracts trigger-aligned 48-sample oscilloscope waveforms, per-track peak/RMS VU meters, LUFS loudness estimates, and 24-band log-spaced spectra via real 256-point Radix-2 FFT (`audio.hann_window` + `audio.fft_radix2_inplace`).
  - **Lossless RFC 9639 FLAC export (`pkg/flac`)**: Renders seamless 48,000 Hz, 16-bit stereo PCM loops and encodes genuine `fLaC` streams (~56% of raw PCM size, verified bit-exact on encode → probe → decode round-trip).
- **Unified Dual Frontends in One Native Binary (`main.blood`)**:
  - **Metal GPU GUI (`gui_app.blood`)**: macOS unified toolbar (`ui.SurfaceMode.Standard { unified_toolbar: true }`) with top-left traffic-light safe zone, animated GPU brand orb, clickable 8×16 illuminated Liquid-Glass step pads with playhead column highlight, `motion.ease_at(Ease.glide())`-shaped VU meters, draggable horizontal Liquid-Glass splitter (`v.on_drag`), live GPU vector **Oscilloscope** & **24-Band FFT Spectrum** on `v.canvas`, interactive Ladder Filter & Master rack, and frosted Liquid-Glass modals (`Theme & Accent Studio`, `Export FLAC`, `Help`).
  - **Terminal Tracker (`tui_app.blood`)**: 24-bit truecolor retained-frame TUI (`pkg/tui`) synchronized with the same `AppState`, `ThemeMode`, and 6 `AccentPreset`s, featuring an aligned 8×16 step tracker, per-track block VU meters, 9-row Unicode oscilloscope, 24-band vertical FFT spectrum, and headless `--tui-dump` capture.
- **Formal Verification & Test Suite (`verify_tests.blood`)**:
  - Exhaustive BFS state-space exploration (`Spec.explore`, deadlock freedom), Tarjan SCC temporal liveness (`Spec.liveness`), formal conformance replay against the real reducer (`Spec.conform`), fail-first mutation gate (`verify.breaks` catching a planted BPM overflow bug), `@budget(max_heap_allocs: 0)` zero-alloc DSP kernel verification, 180 property-based testing trials (`verify.property`) proving bounded finite PCM and parameter invariants, bit-exact 48 kHz stereo FLAC round-trip testing, and headless `tui.TestApp` + `ui.FakeShell` UI tests.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, `blood 0.0.23 (#d1b78d0b)`):

### Toolchain & Test Loop Times

| Command | Time | Result / Notes |
|---|---|---|
| `blood check` (warm) | **717.9 ms** | `ok: check` (full type, ownership, and effect check) |
| `blood lint` | **923.4 ms** | `ok: 0 lint findings` across all modules |
| `blood test` (all 9 tests, uncached `BLOOD_NO_VERDICT_CACHE=1`) | **12.55 s** | `passed=9 failed=0 skipped=0 refused=0` (BFS model check, Tarjan liveness, conformance replay, mutation gate, `@budget(max_heap_allocs: 0)` DSP kernel, 180 PBT trials, bit-exact 48 kHz FLAC round-trip, headless GUI & TUI tests) |

### Build Times & Executable Sizes

| Target Entrypoint | Profile | Build Time | Executable Size | Contents |
|---|---|---|---|---|
| `synth_daw.tui.main` | Release (`blood build`) | **7.12 s** | **1.23 MiB** (`1,290,654 B`) | TUI Tracker + 8-track DSP + `pkg/audio` + `pkg/flac` |
| `synth_daw.gui.main` | Release (`blood build`) | **4.70 s** | **1.69 MiB** (`1,770,894 B`) | Metal GPU GUI + 8-track DSP + `pkg/audio` + `pkg/flac` |
| `synth_daw.main` | Release (`blood build`) | **4.20 s** | **2.47 MiB** (`2,585,247 B`) | **Unified Dual GUI + TUI + CLI FLAC Exporter** in one binary |
| `synth_daw.main` | Dev (`blood build --dev`) | **3.07 s** | **5.26 MiB** (`5,519,599 B`) | Unoptimized `-O0` debug build |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint | Output |
|---|---|---|---|---|
| CLI `--help` startup | **150.0 ms** | **4.72 MiB** | **1.72 MiB** | CLI usage summary |
| `--export-flac` (2 bars @ 48 kHz 16-bit stereo = 4.07 s audio) | **110.0 ms** | **8.03 MiB** | **4.66 MiB** | `195,254` frames → `441,279 B` FLAC vs `781,016 B` raw PCM (**56%**, ~37× real-time) |
| `--tui-dump` (2× 128×34 24-bit truecolor ANSI frames + live DSP) | **30.0 ms** | **6.50 MiB** | **2.58 MiB** | `tui-tracker.ansi` + `tui-light.ansi` |
| `--screenshot` (4× Retina 2x `2840×1760` Metal GPU PNG renders) | **590.0 ms** | **93.89 MiB** | **90.03 MiB** | 4× Retina 2x PNGs across Dark/Light/Accents/Modal |

## Running

Run all commands from inside `synth-daw/`:

```sh
# Launch native Metal GPU desktop GUI (default)
blood run

# Launch full-screen 24-bit truecolor Terminal Tracker
blood run -- --tui

# Render 2 seamless bars (48 kHz 16-bit stereo) directly to lossless FLAC
blood run -- --export-flac mix.flac --preset 1

# Capture 4 headless Retina 2x Metal GPU screenshots
blood run -- --screenshot /tmp/synth-shots

# Capture 2 headless 24-bit truecolor ANSI TUI snapshots
blood run -- --tui-dump /tmp/synth-tui

# Show CLI options and keybindings
blood run -- --help
```

## Testing & Verification

```sh
blood check
blood lint
blood test
blood build -o /tmp/synth-daw
```

## Keybindings (Shared Across GUI & TUI)

| Key | Action |
|---|---|
| `Space` | Play / Pause transport |
| `n` / `b` | Step playhead forward / backward |
| `1` / `2` / `3` | Load built-in preset (Synthwave Drive / Acid Techno / Ambient Glass) |
| `hjkl` / `↑ ↓ ← →` | Move cursor in the 8×16 step matrix |
| `Enter` | Toggle active step pad under cursor |
| `m` / `s` | Toggle Mute / Solo on selected track |
| `-` / `+` | Adjust selected track gain (TUI) |
| `[` / `]` | Decrease / Increase BPM (`60..200`) |
| `f` / `F` | Sweep Master Ladder Filter Cutoff down / up (`180..14000 Hz`) |
| `r` / `R` | Decrease / Increase Ladder Filter Resonance (`0..92%`) |
| `e` | Open Export Lossless FLAC dialog |
| `t` / `T` / `p` | Cycle accent preset / Toggle Dark ↔ Light / Open Theme & Accent Studio |
| `?` / `Esc` / `q` | Help / Close modal or toast / Quit |
