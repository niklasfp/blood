---
name: blood-gallery-sync
description: >-
  Check for new Blood toolchain releases, detect newly added or changed pkg/ui, pkg/tui,
  and pkg/* APIs against ui-gallery, notify the user before upgrading, and safely sync
  the gallery when approved.
---

# Blood Update Notifier & `ui-gallery` Sync Skill

Use this skill whenever the user wants to:
- Check whether a newer Blood compiler/package release is available (`blood update --check`)
- Audit `ui-gallery/` for new `ui.kit` controls, `tui.kit` widgets, `ui.Style` / `SurfaceMode` / `Glass` / `tui.Border` renderer options, or newly added `pkg/*` packages
- Be **informed and asked before upgrading** Blood or modifying lockfiles
- Apply an approved Blood upgrade and wire new controls/packages into `ui-gallery/`

## Golden Rule: Always Notify Before Updating

**NEVER** run `blood update` or `blood pkg update` automatically during a check or scheduled monitor run.
1. Always run the read-only check first (from the repo root):
   ```sh
   ./ui-gallery/scripts/sync_blood.sh --check
   ```
   (Add `--notify` on macOS/Linux to also deliver a desktop OS notification if an update or API drift is detected.)
2. Present a concise **Update & Drift Summary** to the user:
   - Current installed Blood version vs. latest release version + release notes URL
   - New `ui.kit/*` or `tui.kit/*` modules not yet listed in `ui-gallery`'s `--coverage`
   - New or changed `ui.Style` / `ui.SurfaceMode` / `ui.Glass` / `tui.Border` / `terminal.ColorDepth` / `terminal.Glyphs` options
   - Newly available `pkg/*` packages in `blood guide packages`
3. **Wait for explicit user approval** before running `--apply`.

## Approved Upgrade Workflow

Once the user confirms they want to upgrade:

1. **Apply toolchain & lockfile upgrade:**
   ```sh
   cd ui-gallery
   ./scripts/sync_blood.sh --apply
   ```
2. **Check migration notes & apply compiler rewrites if crossing a minor/patch break:**
   - Read `~/.blood/toolchains/v<NEW>/share/migrations/UPGRADE.md`
   - If rewrites apply: `blood rewrite --to <NEW> --from <OLD>` then `--apply`
3. **Wire newly added controls or `pkg/*` showcases** following [`ui-gallery/UPDATING.md`](../../../ui-gallery/UPDATING.md):
   - Add new deps to `ui-gallery/package.blood` and run `blood pkg lock`
   - Register story/knob/message entries in `model.blood` and `state.blood` (including `coverage_report()`)
   - Implement GUI & TUI views in the appropriate `gui_stories.blood` / `tui_stories.blood` / `pkg_*.blood` module
   - Update formal verification & integration tests in `verify_tests.blood`
4. **Run the full verification & visual audit gate:**
   ```sh
   cd ui-gallery
   ./scripts/sync_blood.sh --verify
   ```
   Inspect every generated Retina 2x PNG in `/tmp/ui-gallery-audit/` with `read_file` before updating `ui-gallery/assets/` and `ui-gallery/README.md`.

## Optional Recurring Check

The user can also check from inside the running GUI (`Check Updates` button or `ui-gallery --check-updates`), run `./scripts/sync_blood.sh --check --notify` manually or via macOS `launchd`/cron, or use `/schedule` in chat to periodically run `--check` and report back before taking any action.
