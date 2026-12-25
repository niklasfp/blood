# git-browser

A standalone dual-frontend **Git repository browser** (a la `gitui`) built in [Blood](https://github.com/anomalyco/blood), pairing a **native Metal/GPU desktop GUI** (`pkg/ui`) and a **full-screen Terminal UI** (`pkg/tui`) over a single shared Elm/TEA core and pure-Blood Git read engine (`pkg/git`).

## Highlights

- **100% shared core (`model.blood`, `state.blood`, `repo.blood`, `graph.blood`, `highlight.blood`)**:
  - Pure-Blood local Git reads via `pkg/git` (SIMD `.git/index` reader, `.pack`/`.idx`, refs, `git.rev.Walk` topological history, `git.status`, `git.diff`) — zero `git` subprocesses for browsing!
  - Mutating actions (stage, unstage, stage all, discard, commit, checkout, create branch, stash push/pop) isolated behind a mockable `GitWrite` service using explicit-argv `std.sys.Process`.
  - Syntax-highlighted unified & side-by-side split diffs powered by `pkg/diff` and `pkg/syntax`.
  - Global fuzzy finder across tracked files, branches, tags, and commits powered by `pkg/fuzzy`.
  - Topological commit graph lane solver rendered as compact Unicode lanes (`●`, `◆`, `│`) in the TUI and smooth cubic Bézier curves + node rings on GPU `v.canvas` in the GUI.
- **Two frontends in one binary**:
  - **GUI (`gui_app.blood`)**: Native Metal GPU desktop app showcasing Blood's **Liquid Glass** surfaces (`ui.Glass`, `ui.GlassRim` Fresnel glow + chromatic prism dispersion), Apple squircle corners, 2-stop GPU linear gradients, frosted blur modal overlays (`frost: 0.82` + slide-up `enter_dy`), native macOS **SF Symbols**, **draggable vertical & horizontal Liquid-Glass splitters** (`v.on_drag`), spring-animated `+add/-del` diff velocity bars (`v.spring_size()`), an animated GPU spinning/breathing brand emblem, windowed O(1)-per-frame virtualization for multi-thousand-commit histories, headless Retina 2x PNG screenshot capture (`--screenshot`), and a live **vector `v.canvas` commit graph** with cubic Bézier curves, ambient glow strokes, and GPU-drifting energy pulses (`Drift.Slide` + `Drift.Breathe`).
  - **TUI (`tui_app.blood`)**: Retained-frame terminal app with a non-blocking background Git worker (`scope`/`fork` + `std.sync.Channel` + `terminal.WakeChannel`), resizable split panes (`<`/`>`, `{`/`}`), `tui.kit` panels/tabs/modals/toasts/hints, `+add/-del` block velocity meter, and `tui.TextInputState` inputs.
- **Formal verification & tests (`verify_tests.blood`, `repo_tests.blood`)**:
  - Exhaustive BFS state-space model checking (`Spec.explore`), Tarjan SCC temporal liveness (`Spec.liveness`), formal conformance replay against the real `state.reduce` (`Spec.conform`), fail-first mutation gate (`verify.breaks`), 570+ property-based testing trials with ShortLex shrinking (`verify.property`), `ensures` postconditions, `@budget(max_heap_allocs: 0)` zero-alloc checks, 1,200-commit DAG stress tests, headless `tui.TestApp` and `ui.FakeShell` tests, and real temporary `.git` E2E tests.

## Running

Run commands from inside `git-browser/`:

```sh
# Launch native GPU GUI for the parent repo (or current dir by default)
blood run -- ..

# Launch full-screen TUI for the parent repo
blood run -- --tui ..

# Or invoke either frontend entrypoint directly
blood run git_browser.gui.main -- ..
blood run git_browser.tui.main -- ..

# Render 4 headless Retina 2x Metal GPU screenshots (Status, Log, Split Diff, Fuzzy Modal)
blood run -- --screenshot /tmp/shots ..

# Show CLI help
blood run -- --help
```

## Testing & Verification

```sh
blood check
blood lint
blood test
blood build -o /tmp/git-browser
```

## Keybindings (Shared Across GUI & TUI)

| Key | Action |
|---|---|
| `1` – `4` | Switch tabs: Status, Log, Branches, Files |
| `j` / `k` / `↑` / `↓` | Move selection (`g` / `G` jump top/bottom in TUI) |
| `Tab` | Toggle Unstaged ↔ Staged pane (or next tab) |
| `s` / `Space` | Stage or unstage selected file |
| `a` | Stage all changes |
| `x` | Discard unstaged changes / delete untracked file (with confirmation) |
| `c` | Open Commit dialog |
| `b` | Create & checkout new branch |
| `Enter` | Checkout selected branch (Branches tab) |
| `v` | Toggle Unified ↔ Side-by-side Split diff |
| `d` / `u` / `PgDn` / `PgUp` | Scroll diff or page commits/files |
| `<` / `>` / `{` / `}` | Resize sidebar / Unstaged-Staged split (or drag handles in GUI) |
| `/` or `⌘P` / `Ctrl+P` | Open global fuzzy finder (files, branches, commits) |
| `S` / `P` | Stash push / Stash pop |
| `r` | Refresh repository snapshot |
| `?` | Toggle keyboard shortcut help |
| `Esc` / `q` | Close modal / Dismiss toast / Quit |
