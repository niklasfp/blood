# shader-studio

A standalone native Metal GPU **Live WGSL Shader, OpenPBR 3D Material & Procedural Noise Studio** built in [Blood](https://github.com/anomalyco/blood), featuring a **viewport-first Shadertoy / Blender-inspired Liquid Glass UI** (`pkg/ui`), a live-editable WGSL code editor with inline `shader.load_source` diagnostics, a 3D ray-shaded studio sphere across all 20 OpenPBR materials (`pkg/materials`), 5 analytical-gradient procedural noise fields (`pkg/noise`), and a real-time 3D `.cube` LUT + ACES color-grading pipeline (`pkg/color`) with a live 24-bin RGB Histogram scope.

## Screenshots (Retina 2x Headless Metal GPU, `--screenshot`)

### Live WGSL Editor & Aurora Liquid Plasma
![Aurora Liquid Plasma WGSL shader filling the hero viewport with the floating Live WGSL Editor showing Compiled 4 params, floating Inspector HUD with live 24-bin RGB scope, and floating bottom filmstrip dock](assets/gui-wgsl-aurora.png)

### OpenPBR 3D Studio Sphere — Brushed Brass + Teal & Orange 3D LUT
![Ray-shaded 3D Brushed Brass OpenPBR material sphere with tangent-space bump relief, 3-point softbox lighting, cyclorama floor shadow, Teal & Orange 3D cube LUT, OpenPBR telemetry bars, and 20-material filmstrip](assets/gui-pbr-brass.png)

### Procedural Noise Lab — Domain-Warped Nebula fBm + Cyberpunk LUT
![Domain-warped Simplex fBm noise field with analytical pullback gradient lighting, Cyberpunk 3D cube LUT, interactive scale/octave/warp/relief sliders, and live RGB histogram](assets/gui-noise-lab.png)

### Light Porcelain Glass + Mint Emerald — Carrara Marble & Kodak 2383 LUT
![Light Porcelain Glass theme with Mint Emerald accent showcasing a ray-shaded Carrara Marble OpenPBR 3D sphere with Kodak 2383 3D LUT and clearcoat/subsurface telemetry](assets/gui-light-marble.png)

### Frosted Theme & Accent Studio — Blood Crimson over Chromatic Orbital Rings
![Frosted macOS Liquid Glass Theme & Accent Studio modal in Dark Obsidian with Blood Crimson accent floating over the Chromatic Orbital Rings WGSL shader](assets/gui-theme-studio.png)

## Architecture & Highlights

- **Viewport-First Liquid-Glass Studio (`gui_app.blood`)**:
  - Full-bleed native macOS Liquid-Glass top titlebar (`ui.SurfaceMode.Standard { unified_toolbar: true }` with native `Window.set_traffic_light_inset` + `Window.titlebar_insets()` dynamic safe inset) and semantic `ui.View.cursor` pointer shapes (`.Pointer`, `.Text`, `.ResizeEW`), housing mode switchers (`WGSL Shader` | `OpenPBR 3D` | `Noise Field`), Play/Pause transport (`Space`) + live `t` readout, Live WGSL Editor toggle (`e`), Inspector HUD toggle (`i`), PNG Export (`x`), and Theme Studio (`p`).
  - **Giant Hero Live Viewport** backed by live GPU texture uploads (`Window.replace_image` + `v.image_styled`), surrounded by non-overlapping translucent Liquid-Glass floating drawers:
    - **Left Live WGSL Code Editor Drawer**: real-time editable WGSL source via `v.on_input` + active-line `v.field`, syntax coloring, proportional vertical scrollbar, one-click snippet/error test buttons, and instant `shader.load_source` recompilation with inline `✓ Compiled · N params` or red `Line N: <error>` diagnostics.
    - **Right Collapsible & Resizable HUD Drawer**: draggable vertical Liquid-Glass splitter (`22%..42%`), live **24-bin RGB Histogram scope** on `v.canvas_static`, interactive `ui.kit.slider` controls, 5 3D `.cube` LUT filter chips, ACES toggle, and OpenPBR physical channel telemetry bars.
    - **Floating Bottom Filmstrip Preset Dock**: live color/metallic swatch cards with single-line fitted labels and a proportional horizontal scrollbar for browsing all 20 OpenPBR materials.
- **4 Generative & Grading Engines**:
  - **`shaders.blood` (`pkg/shader`)**: 4 custom WGSL shaders (**Aurora Liquid Plasma**, **Chromatic Orbital Rings**, **Quantum Interference**, **Obsidian Prism Glass**) compiled with `shader.load_source` and rendered deterministically with `Shader.render_cpu`.
  - **`pbr.blood` (`pkg/materials`, `pkg/math`)**: Ray-shaded 3D studio sphere evaluating all **20 calibrated OpenPBR materials** (`materials.catalog()` + `materials.eval_recipe`) with spherical UV mapping, finite-difference tangent-space bump mapping from `MatSample.height_m`, GGX + Smith-Schlick specular, Schlick Fresnel, clearcoat, grazing fuzz/sheen, subsurface wrap, softbox IBL, 3-point lighting, and cyclorama floor shadows.
  - **`noise_engine.blood` (`pkg/noise`)**: **5 procedural noise fields** (**Nebula Warp**, **Volcanic Ridge**, **Worley Crystal**, **Curl Fluid**, **Veined Marble**) with analytical gradient lighting from `Sample.gradient` / `Warp.pullback` / `Cell.f2_minus_f1.gradient`.
  - **`grading.blood` (`pkg/color`, `pkg/image`)**: **5 procedural 3D `.cube` LUTs** (`Neutral`, `Teal & Orange`, `Kodak 2383`, `Cyberpunk`, `Noir B&W`) parsed via `color.CubeLut.parse` and sampled via `CubeLut.sample(..., .Trilinear)`, paired with `color.white_balance`, `color.exposure`, ACES filmic tone mapping, a **`@budget(max_heap_allocs: 0)`** zero-allocation pixel grading kernel (`grade_pixel`), and `image.png_encode` export.
- **Formal Verification & Tests (`verify_tests.blood`, `gui_app.blood`)**:
  - Exhaustive BFS state-space model check (`Spec.explore`), Tarjan SCC temporal liveness (`Spec.liveness`), formal conformance replay against the real `shader_studio.state.reduce` (`Spec.conform`), fail-first mutation gate (`verify.breaks`), `@budget(max_heap_allocs: 0)` verification across all 5 LUTs, 150-trial property-based clamping checks (`verify.property`), deterministic WGSL compilation + syntax-error line diagnostic verification, 20-material `MatSpec.is_physical()` + sphere render check, 5-field noise check, `image.png_encode` → `image.decode` pixel-exact round-trip, and headless `ui.FakeShell` GUI test.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, `blood 0.0.30 (#76630ce8)`):

### Toolchain & Test Loop Times

| Command | Wall Time | Result |
|---|---|---|
| `blood check` (warm) | **189 ms** | `ok: check` |
| `blood lint` | **107 ms** | `ok: 0 lint findings` |
| `blood test` (all 12 tests, uncached `BLOOD_NO_VERDICT_CACHE=1`) | **13.85 s** | **12 / 12 passed**, 0 failed |

### Build Times & Executable Sizes

| Target | Profile | Build Time | Executable Size |
|---|---|---|---|
| `shader_studio.main` | Release (`blood build --release`) | **25.87 s** | **2.45 MiB** (`2,567,918 B`) |
| `shader_studio.main` | Dev (`blood build --dev`) | **2.42 s** | **9.58 MiB** (`10,048,718 B`) |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint |
|---|---|---|---|
| CLI `--help` startup | **0.15 s** | **4.56 MiB** (`4,784,128 B`) | **1.70 MiB** (`1,786,216 B`) |
| `--export` (`960×560` Brushed Brass OpenPBR 3D + Teal & Orange 3D LUT + PNG encode) | **0.30 s** | **12.16 MiB** (`12,746,752 B`) | **8.80 MiB** (`9,224,576 B`) |
| `--screenshot` (5× Retina 2x `2760×1720` Metal GPU screenshots: 2× WGSL + 2× `1020×600` OpenPBR + 1× `1020×600` Noise) | **20.67 s** | **91.92 MiB** (`96,387,072 B`) | **81.13 MiB** (`85,066,472 B`) |

> **Note:** In `--screenshot`, the two WGSL frames run through `pkg/shader`'s CPU reference interpreter (`680×400` per frame) and Metal renders 5× Retina 2x `2760×1720` offscreen surfaces (~19 MiB framebuffer + PNG buffers), accounting for most of the wall time and GPU surface footprint. Real-time interactive viewport playback runs smoothly at `480×280`.

## Running

Run commands from inside `shader-studio/`:

```sh
# Launch native Metal GPU Shader Studio (default)
blood run

# Export a 960x560 graded PNG directly from CLI
blood run -- --export /tmp/brass.png --mode pbr --preset 3 --lut 1

# Capture all 5 Retina 2x headless Metal GPU screenshots
blood run -- --screenshot assets

# Show CLI help & keybindings
blood run -- --help
```

## Testing & Verification

```sh
blood check
blood lint
blood test
blood build -o /tmp/shader-studio
```

## Keybindings

| Key | Action |
|---|---|
| `1` / `2` / `3` | Switch WGSL Shader / OpenPBR 3D / Noise Field |
| `[` / `]` or `←` / `→` | Previous / Next preset |
| `Space` | Play / Pause real-time animation |
| `e` | Toggle Live WGSL Code Editor |
| `i` | Toggle Floating Inspector HUD |
| `l` | Cycle 3D `.cube` LUT presets |
| `t` / `T` / `p` | Cycle Accent / Toggle Dark↔Light / Theme & Accent Studio |
| `x` | Export `960×560` graded PNG to disk |
| `<` / `>` | Resize Floating Inspector HUD drawer (or drag the glass splitter) |
| `r` / `Esc` / `q` | Reset parameters / Close modal / Quit |
