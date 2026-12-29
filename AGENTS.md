# AGENTS.md

This repository is a sandbox for experimenting with and building apps in the [Blood](https://github.com/anomalyco/blood) programming language.

## Repository Architecture: Standalone Experiments

Every experiment, prototype, or app lives in its own top-level directory (for example, `hello/`, `cli-tool/`, `sql-demo/`) and **must be completely standalone**:

- **No root workspace:** Do **not** create a root `workspace.blood` that couples experiments together.
- **Self-contained packages:** Each directory has its own `package.blood` (created with `blood new <name>` or `blood new <name> --lib`), its own `package.lock` (if it uses dependencies), its own tests, and its own `README.md`.
- **Per-app README & performance report:** Every standalone app or experiment **must** have a `README.md` documenting what it tests, how to run and test it, embedded screenshots (for visual apps), and a measured **Build Times, Memory Usage & Executable Size Report** (`blood check`/`lint`/`test`/`build` timings, release vs. dev binary sizes, and `/usr/bin/time -l` peak RSS/memory footprint).
- **App-local screenshot assets:** Store screenshots for visual apps inside that app's own `assets/` folder (e.g., `<app>/assets/*.png`) and embed them with relative links (`assets/...`) in `<app>/README.md`. Never put app screenshots at the repo root.
- **No cross-experiment coupling:** Do not reference sibling experiment folders with `.Path` dependencies unless explicitly requested. Any experiment folder should remain runnable if copied elsewhere.
- **Run commands inside the experiment folder:** Always run `blood test`, `blood check`, `blood lint`, `blood run`, `blood build`, and `blood pkg ...` from inside the target experiment directory.

## Blood Skill & Reference Docs

- **Read the Blood skill first:** [`.agents/skills/blood/SKILL.md`](.agents/skills/blood/SKILL.md) (plus [`references/language.md`](.agents/skills/blood/references/language.md), [`references/errors.md`](.agents/skills/blood/references/errors.md), and [`references/traps.md`](.agents/skills/blood/references/traps.md)).
- **Offline CLI guides:** Use `blood guide list` and `blood guide <topic>` (`std`, `packages`, `ffi`, `effects`, `bytes`, `concurrency`, `testing`, `ui`, `perf`, `style`, `naming`).
- **API inspection:** Inside a Blood project, use `blood map --sig 'std.*'` to discover signatures and `blood show --docs <symbol>` for details.

## Toolchain & Workflow

- The Blood CLI is installed under `$HOME/.blood/bin/blood`. If `blood` is not on `PATH` in a shell session, prepend `export PATH="$HOME/.blood/bin:$PATH"`.
- **Inner loop:** Edit `.blood` files and run `blood test` inside the experiment directory (skips redundant full checks while iterating).
- **Finish gate:** Before finishing any task, run inside the experiment directory:
  1. `blood check`
  2. `blood lint`
  3. `blood test`
  4. `blood build` (or `blood run`) for executable apps
- **Verification & visual checks:** When evaluating Blood features, pair unit tests with `pkg/verify` formal model checking, conformance checks, property-based testing, `requires`/`ensures` contracts, and `@budget(max_heap_allocs: 0)` where appropriate. For `pkg/ui` apps, support headless Retina GPU screenshots (`ui.SurfaceMode.Headless` + `Window.screenshot`) so remote visual verification is fast and repeatable.
- **macOS window chrome (`pkg/ui`):** `ui.SurfaceMode.Headless` does not draw AppKit traffic-light buttons, whereas live macOS `ui.SurfaceMode.Standard` uses a full-size transparent titlebar over the top-left corner (`~x: 12..74pt, y: 10..32pt`). Always open desktop windows with `ui.SurfaceMode.Standard { unified_toolbar: true, ... }` and render a full-bleed top titlebar/toolbar with an `84pt` left traffic-light safe inset so traffic lights sit cleanly centered and empty bar space drags the window.
- **Pre-alpha notice:** Blood is early pre-alpha with no backward-compatibility guarantees before 1.0, and its cryptography/TLS packages are unaudited (never use them for production security).

## Git Conventions

- Keep changes scoped to the relevant standalone experiment directory unless updating shared repo documentation or skills.
- Never commit `.blood/` stores, compiled artifacts, or `.env` files.
- Commit `package.lock` inside an experiment directory when that experiment declares dependencies.
