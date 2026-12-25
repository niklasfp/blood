# synth-daw

A standalone dual-frontend **8-Track Real-Time Synth & Step-Sequencer Mini-DAW with Live macOS CoreAudio Playback & Lossless FLAC Export** built in [Blood](https://github.com/anomalyco/blood), pairing a **tactile hardware-synth Metal GPU desktop GUI** (`pkg/ui`) and a **full-screen 24-bit truecolor Terminal Tracker** (`pkg/tui`) over a single shared Elm/TEA core, deterministic pure-Blood DSP synthesizer (`pkg/audio` + `pkg/flac` + `pkg/motion`), and a low-latency native macOS CoreAudio `AudioQueue` C FFI backend (`native/coreaudio_out.c`).

## Screenshots

### Native Metal GPU Hardware-Synth Faceplate (`--screenshot`, Retina 2x)

#### Synthwave Drive — Dark Anodized Hardware + Electric Indigo
![Tactile hardware-synth faceplate in Dark Anodized + Electric Indigo showing recessed OLED oscilloscope and 24-band FFT spectrum, 2x2 vector GPU rotary filter knobs, Roland-style 4-bank beat header rails, and 8x16 backlit silicone step pads](assets/gui-sequencer-dark.png)

#### Acid Techno — Dark Anodized Hardware + Blood Crimson
![Acid Techno preset with Blood Crimson accent, high-resonance 1650 Hz 4-pole ladder filter rotary dial visibly shaping the 24-band OLED FFT spectrum and fiery oscilloscope waveform](assets/gui-crimson-acid.png)

#### Ambient Glass — Light Brushed Aluminum Faceplate + Obsidian OLED + Mint Emerald
![Teenage Engineering-inspired Light Brushed Aluminum faceplate with high-contrast dark recessed OLED analyzer screen, rotary encoder knobs, and Mint Emerald backlit step pads running Ambient Glass](assets/gui-light-emerald.png)

#### Frosted Liquid-Glass Theme & Accent Studio (`t` / `T` / `p`)
![Frosted macOS Liquid Glass Theme & Accent Studio modal (frost: 0.82) with Dark/Light switcher and 6 live accent presets over Synthwave Drive](assets/gui-theme-studio.png)

### Terminal Tracker UI (`--tui`, captured via 24-bit truecolor `--tui-dump`)

#### TUI Tracker — Dark Obsidian + Electric Indigo (Synthwave Drive)
![Full-screen 24-bit truecolor Terminal Tracker in Dark mode with 8x16 beat-grouped step matrix, per-track VU meters, live Unicode oscilloscope, and 24-band vertical FFT spectrum](assets/tui-tracker.png)

#### TUI Tracker — Light Mode + Mint Emerald (Ambient Glass)
![Full-screen 24-bit truecolor Terminal Tracker in Light mode with Mint Emerald accent running Ambient Glass](assets/tui-light.png)

## Highlights

- **Real-Time Low-Latency macOS CoreAudio Playback (`audio_engine.blood`, `native/coreaudio_out.c`)**:
  - Streams 48,000 Hz stereo `f32` PCM directly from Blood's zero-allocation 8-voice `SynthEngine` into a lock-free SPSC ring buffer backed by macOS CoreAudio `AudioQueue` (`-framework AudioToolbox`, 3× 512-frame buffers ≈ 10.67 ms per block, ~42 ms target queue).
  - **Zero child processes & zero orphan leaks**: runs in a scoped `fork` worker thread (`std.tasks.PoolTasks`) with `defer CoreAudioSys.close()` (`AudioQueueStop` + `AudioQueueDispose`), immediate ring-buffer flush + smooth anti-click exponential decay on Pause, and clean join on Quit.
  - **Live interactive response across both GUI and TUI**: toggling step pads, switching presets (`1`/`2`/`3`), adjusting BPM (`[`/`]`) or swing, muting/soloing tracks (`m`/`s`), or sweeping filter cutoff (`f`/`F`), resonance (`r`/`R`), reverb, and drive updates the live sound within ~10–30 ms while driving real audio-reactive playhead stepping, oscilloscope traces, 24-band FFT spectrum bars, and per-track VU meters.
  - **100% silent & deterministic tests**: `CoreAudioSys` is only opened by interactive `--gui`/`--tui` modes; `blood test`, `--screenshot`, `--tui-dump`, and `--export-flac` never touch audio hardware.
- **Shared 8-Track Pure-Blood DSP & Sequencer Core (`model.blood`, `dsp.blood`, `state.blood`)**:
  - **8×16 step-sequencer matrix** across 8 synthesized voices (**Kick**, **Snare**, **Hi-Hat**, **Clap**, **Acid Bass**, **Lead**, **Pad**, **Arp**) with **3 built-in musical presets** (*Synthwave Drive*, *Acid Techno*, *Ambient Glass*), tempo (`60..200` BPM), MPC swing (`50..72%` via `audio.Groove.mpc`), per-track gain/pan/mute/solo, and master filter cutoff (`180..14000 Hz`), resonance (`0..92%`), space reverb (`0..80%`), and tape drive (`0..100%`).
  - **Zero-allocation inner synth kernel (`@budget(max_heap_allocs: 0)`)**: `SynthEngine.step_sample` runs all 8 voices (`audio.PolyBlepOsc`, 4-pole ZDF `audio.LadderFilter`, Andrew Simper `audio.CytomicSvf`, `audio.fast_sin01`, `audio.equal_power_pan`, `audio.tanh7` soft-clip ceiling) strictly on the stack with **zero heap allocations** and samples guaranteed finite in `[-1.0, 1.0]`.
  - **Lossless RFC 9639 FLAC export (`pkg/flac`)**: Renders seamless 48,000 Hz, 16-bit stereo PCM loops and encodes genuine `fLaC` streams (~56% of raw PCM size, verified bit-exact on encode → probe → decode round-trip).
- **Tactile Hardware-Synth GUI & Synchronized Terminal Tracker (`gui_app.blood`, `tui_app.blood`, `main.blood`)**:
  - **Metal GPU Hardware Faceplate (`gui_app.blood`)**: Full-bleed macOS unified toolbar (`ui.SurfaceMode.Standard { unified_toolbar: true }` with `84pt` left traffic-light safe inset), live `48kHz COREAUDIO` status LED, tactile bank switches (`01` / `02` / `03`), recessed obsidian OLED display housing side-by-side live vector **Oscilloscope** & **24-Band FFT Spectrum**, **2×2 vector GPU rotary hardware knobs** (`CUTOFF`, `RESONANCE`, `SPACE REV`, `TAPE DRIVE`) with 270° LED value collars and radial needles, draggable anodized rack splitter, and an 8×16 backlit silicone drum-machine step pad matrix with Roland-inspired 4-bank beat color rails and `motion.ease_at(Ease.glide())`-shaped VU meters.
  - **Terminal Tracker (`tui_app.blood`)**: 24-bit truecolor retained-frame TUI (`pkg/tui`) woken live by `terminal.WakeChannel` + `std.sync.Channel` from the CoreAudio worker thread so playhead, Unicode oscilloscope, 24-band vertical FFT spectrum, and per-track VU bars animate in lockstep with the audio.
- **Formal Verification & Test Suite (`verify_tests.blood`)**:
  - Exhaustive BFS state-space exploration (`Spec.explore`, deadlock freedom), Tarjan SCC temporal liveness (`Spec.liveness`), formal conformance replay against the real reducer (`Spec.conform`), fail-first mutation gate (`verify.breaks` catching a planted BPM overflow bug), `@budget(max_heap_allocs: 0)` zero-alloc DSP kernel verification, 180 property-based testing trials (`verify.property`), bit-exact 48 kHz stereo FLAC round-trip testing, live `LiveSequencer` streaming/pause/edit test, and headless `tui.TestApp` + `ui.FakeShell` UI tests.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, `blood 0.0.23 (#d1b78d0b)`):

### Toolchain & Test Loop Times

| Command | Time | Result / Notes |
|---|---|---|
| `blood check` (warm) | **650 ms** | `ok: check` (full type, ownership, effect, and C FFI check) |
| `blood lint` | **570 ms** | `ok: 0 lint findings` across all modules |
| `blood test` (all 10 tests, uncached `BLOOD_NO_VERDICT_CACHE=1`) | **9.21 s** | `passed=10 failed=0 skipped=0 refused=0` (BFS model check, Tarjan liveness, conformance replay, mutation gate, `@budget(max_heap_allocs: 0)` DSP kernel, 180 PBT trials, bit-exact 48 kHz FLAC round-trip, live audio sequencer test, headless GUI & TUI tests) |

### Build Times & Executable Sizes

| Target Entrypoint | Profile | Build Time | Executable Size | Contents |
|---|---|---|---|---|
| `synth_daw.tui.main` | Release (`blood build`) | **4.86 s** | **1.25 MiB** (`1,308,186 B`) | TUI Tracker + CoreAudio live synth + `pkg/audio` + `pkg/flac` |
| `synth_daw.gui.main` | Release (`blood build`) | **5.00 s** | **1.91 MiB** (`2,005,610 B`) | Metal GPU Hardware Faceplate + CoreAudio live synth + `pkg/audio` + `pkg/flac` |
| `synth_daw.main` | Release (`blood build`) | **1.36 s** | **2.51 MiB** (`2,635,962 B`) | **Unified Dual GUI + TUI + CoreAudio + CLI FLAC Exporter** in one binary |
| `synth_daw.main` | Dev (`blood build --dev`) | **2.28 s** | **5.49 MiB** (`5,753,834 B`) | Unoptimized `-O0` debug build |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint | Output |
|---|---|---|---|---|
| CLI `--help` startup | **150 ms** | **4.77 MiB** | **1.73 MiB** | CLI usage summary |
| `--export-flac` (2 bars @ 48 kHz 16-bit stereo = 4.07 s audio) | **90 ms** | **8.16 MiB** | **4.66 MiB** | `195,254` frames → `441,279 B` FLAC vs `781,016 B` raw PCM (**56%**, ~45× real-time) |
| `--tui-dump` (2× 128×34 24-bit truecolor ANSI frames + live DSP) | **30 ms** | **6.47 MiB** | **2.56 MiB** | `tui-tracker.ansi` + `tui-light.ansi` |
| `--screenshot` (4× Retina 2x `2840×1760` Metal GPU PNG renders) | **510 ms** | **96.48 MiB** | **92.86 MiB** | 4× Retina 2x PNGs across Dark/Light/Accents/Modal |

## Running

Run all commands from inside `synth-daw/`:

```sh
# Launch native Metal GPU hardware-synth GUI with live macOS CoreAudio playback (default)
blood run

# Launch full-screen 24-bit truecolor Terminal Tracker with live macOS CoreAudio playback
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
| `Space` | Play / Pause live CoreAudio transport |
| `n` / `b` | Step playhead forward / backward |
| `1` / `2` / `3` | Switch Bank (Synthwave Drive / Acid Techno / Ambient Glass) |
| `hjkl` / `↑ ↓ ← →` | Move cursor in the 8×16 step matrix |
| `Enter` | Toggle active step pad under cursor |
| `m` / `s` | Toggle Mute / Solo on selected track |
| `-` / `+` | Adjust selected track gain (TUI) |
| `[` / `]` | Decrease / Increase BPM (`60..200`) |
| `f` / `F` | Sweep Master Ladder Filter Cutoff down / up (`180..14000 Hz`) |
| `r` / `R` | Decrease / Increase Ladder Filter Resonance (`0..92%`) |
| `e` | Open Export Lossless FLAC dialog |
| `t` / `T` / `p` | Cycle accent preset / Toggle Dark ↔ Light / Open Theme & Accent Studio |
| `?` / `Esc` / `q` | Help / Close modal or toast / Stop audio cleanly & Quit |
