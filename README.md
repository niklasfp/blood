# Blood Experiments

A sandbox repository for testing, evaluating, and building standalone experiments and apps in the [Blood](https://github.com/anomalyco/blood) programming language.

## Repository Architecture

Every experiment or app lives in its own top-level folder and is **completely standalone** (its own `package.blood`, `package.lock`, tests, and `README.md` — no root `workspace.blood` and no cross-experiment coupling).

```text
.
├── .agents/skills/blood/   # Official Blood skill & references for coding agents
├── AGENTS.md               # Agent instructions and standalone repo conventions
├── .gitignore              # Ignores Blood stores, native artifacts, and env noise
└── git-browser/            # Dual Metal GPU GUI + Terminal UI Git repo browser
```

## Experiments

| Folder | Description | Blood Features Exercised |
|---|---|---|
| [`git-browser/`](git-browser/README.md) | Dual-frontend Git repository browser (native Metal GPU desktop GUI + full-screen TUI) sharing one Elm/TEA core | `pkg/ui` (Liquid Glass, SF Symbols, springs, `v.canvas`, `v.on_drag` splitters, headless Retina PNG capture), `pkg/tui`, `pkg/git`, `pkg/diff`, `pkg/syntax`, `pkg/fuzzy`, `pkg/verify` (BFS model checking, Tarjan liveness, conformance, mutation gates, property-based testing), `ensures`, `@budget` |

## Getting Started

Ensure Blood is on your `PATH`:

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood --version
```

Create a new standalone experiment:

```sh
blood new my-experiment
cd my-experiment
blood test
blood run
```

Run the finish gate inside any experiment directory:

```sh
blood check
blood lint
blood test
blood build
```

## Updating Blood

```sh
blood update
```
