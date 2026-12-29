# Updating `ui-gallery` for New Blood Releases

This playbook is designed for both humans and coding agents to keep `ui-gallery` synchronized with every new Blood release, `ui.kit` / `tui.kit` control, renderer option, and first-party `pkg/*` library.

---

## 1. One-Command Upgrade & Drift Audit

Run from inside `ui-gallery/` (or anywhere via its full path):

```sh
# 1. Read-only drift & coverage report (default)
./scripts/sync_blood.sh --check

# 2. Upgrade Blood toolchain (if newer), update & lock pkg/* deps, and print drift report
./scripts/sync_blood.sh --apply

# 3. Full verification gate: check, lint, test, release build, GPU --audit & --tui-snap
./scripts/sync_blood.sh --verify
```

`--check` audits five things automatically:
1. Installed `blood --version` vs `blood update --check`, `package.lock`, and `coverage_report()` (`--coverage` if a release binary is built, or `state.blood` fallback).
2. Any new `ui.kit/*.blood` modules in the installed Blood `ui` package not listed in `ui_kit_covered`.
3. Any new `tui.kit/*.blood` modules in the installed Blood `tui` package not listed in `tui_kit_covered`.
4. Current `ui.Style` fields plus `ui.Glass`, `ui.SurfaceMode`, `tui.Border`, `terminal.ColorDepth`, and `terminal.Glyphs` variants from `share/skill/pkg.sig` (with diff hints against `model.blood` and `ui-gallery/*.blood`).
5. Every package in `blood guide packages` partitioned into **Covered in ui-gallery** vs **Available to add**.

---

## 2. Checklist: Adding a New `ui.kit` or `tui.kit` Control

When `./scripts/sync_blood.sh --check` reports a new module in `ui.kit` or `tui.kit` (or a new `ui.Style` / `ui.Glass` / `tui.Border` variant):

1. **Inspect signatures** inside `ui-gallery/`:
   ```sh
   blood map --sig 'ui.kit.*'     # or 'tui.kit.*'
   blood show --docs ui.kit.<symbol>
   ```
2. **`model.blood`**:
   - Add any interactive knob fields to `StoryKnobs` (or global renderer toggles to `EnvState` / mirror enums like `GlassMode`, `CornerMode`, `BorderMode`).
   - Add corresponding `Msg` variants.
3. **`state.blood`**:
   - Handle the new `Msg` variants in `reduce(...)`.
   - Update `story_code_snippet(...)` so the **Code** tab reflects the new control/API.
   - Add the new module name (sorted alphabetically) to `ui_kit_covered:` or `tui_kit_covered:` inside `coverage_report()` (and update `blood_version:` when upgrading Blood).
4. **Render the specimen in GUI & TUI**:
   - **`gui_stories.blood`** (and **`gui_theme.blood`** if new `ui.Style` / token mappings are needed): render the live interactive control in the matching Controls/System story and optionally add a tile in the Overview Specimen Wall.
   - **`tui_stories.blood`**: render the matching `tui.kit` control or capability showcase in the TUI story (this also automatically updates the Duet Live Twin in `gui_twin.blood`).
   - **`gui_app.blood`**: expose quick-tweak controls in the right-hand Inspector panel if the control has live knobs.
5. **`verify_tests.blood`**:
   - Add unit/reducer tests exercising the new `Msg` transitions and invariants.
6. **Verify**: run `./scripts/sync_blood.sh --verify` and `./scripts/sync_blood.sh --check` (confirm `0 new` kit modules).

---

## 3. Checklist: Adding a New `pkg/*` Showcase Story

Follow these exact **6 touchpoints** when adding a new `pkg/*` story (single or grouped packages):

1. **`package.blood` + `blood pkg lock`**:
   - Add `Dep { name: "<pkg>", source: .Blood }` (with minimal `caps: [...]`, `allow_ffi`, or `allow_callbacks` if required; check `blood pkg add <pkg>` output or `blood guide packages`).
   - Run `blood pkg lock` inside `ui-gallery/` to update `package.lock`.
2. **`model.blood`**:
   - Add a new `StoryId` variant (e.g. `Pkg<Topic>`).
   - Add interactive preset/parameter fields to `StoryKnobs` and corresponding `Msg` variants.
3. **`state.blood` + `coverage_report()`**:
   - Add a `StoryMeta` entry (with `category: .Packages`) to `all_stories()`.
   - Update `story_index(...)`, `story_by_index(...)` (and its modulo count), and `NextStory`/`PrevStory` wrap counts in `reduce(...)`.
   - Handle the new `Msg` variants in `reduce(...)` and add a snippet in `story_code_snippet(...)`.
   - Update `stories_count:` and append the new package name(s) alphabetically to `packages_covered:` in `coverage_report()`.
4. **`pkg_*.blood`**:
   - Add pure, deterministic demo helpers (zero ambient `needs` so they are safe inside draw closures) plus GUI/TUI section builders in an existing thematic module (`pkg_media.blood`, `pkg_formats.blood`, `pkg_systems.blood`) or a new `pkg_<topic>.blood` module.
5. **`gui_stories.blood` + `tui_stories.blood` + `gui_app.blood`**:
   - Wire the new `StoryId` in `gui_stories.blood` (GUI Stage/States) and `tui_stories.blood` (TUI + Live Twin).
   - Wire Inspector controls, GPU texture sync (if the story uploads RGBA textures), and a headless audit scene entry in `gui_app.blood` (`list_scenes`, `render_single_scene`, and `run_audit`).
6. **`verify_tests.blood`**:
   - Update the story count upper bound in `GalleryModel` (`step` and `check`) to match `all_stories().len()`.
   - Add pure helper & reducer tests covering the new package showcase.

---

## 4. Handling Breaking Blood Migrations

When upgrading across a Blood release that includes syntax or API migrations:

1. **Read the release migration guide & API diff** bundled with the installed toolchain:
   ```sh
   cat "$HOME/.blood/default/share/migrations/UPGRADE.md"
   cat "$HOME/.blood/default/share/migrations/api-diff.txt"
   ```
2. **Preview and apply automated syntax rewrites** inside `ui-gallery/` (add `--allow-dirty` if your git working tree has uncommitted edits):
   ```sh
   # Preview diffs first (dry run)
   blood rewrite --to X.Y.Z --from A.B.C

   # Apply rewrites in place
   blood rewrite --to X.Y.Z --from A.B.C --apply
   ```
3. **Refresh package dependencies** before re-checking:
   ```sh
   blood pkg update
   blood pkg lock
   blood check --all-errors
   ```
4. **Update version strings**:
   - Bump `blood_version:` in `state.blood` (`coverage_report()`), `usage_text()` in `main.blood`, and the header/report in `README.md`.
5. **Re-run the full gate**: `./scripts/sync_blood.sh --verify`.

---

## 5. Visual Audit & Assets Refresh

Whenever controls, layouts, themes, or `pkg/*` stories change visually:

1. **Generate fresh Retina 2x GPU screenshots & TUI frames**:
   ```sh
   ./scripts/sync_blood.sh --verify
   # Or run just the headless captures with an existing release binary:
   /tmp/ui-gallery-release --audit /tmp/ui-gallery-audit
   /tmp/ui-gallery-release --tui-snap /tmp/ui-gallery-tui
   ```
2. **Inspect the rendered PNGs** in `/tmp/ui-gallery-audit/` (verify typography, contrast, Liquid Glass rendering, `84pt` macOS traffic-light safe inset, zero text clipping or overlap, and Live Twin cell alignment) and check TUI frames in `/tmp/ui-gallery-tui/`.
3. **Refresh committed assets**:
   ```sh
   cp /tmp/ui-gallery-audit/*.png assets/
   ```
   (Keep all screenshots strictly inside `ui-gallery/assets/`—never at the repository root.)
4. **Update `README.md`**:
   - Embed any newly added `assets/*.png` screenshots with relative links (`assets/...`).
   - Update story/package counts, the Blood version string, and the **Build Times, Memory Usage & Executable Size Report** (`/usr/bin/time -l` peak RSS, `blood check`/`lint`/`test`/`build` timings, and dev vs release binary sizes).
