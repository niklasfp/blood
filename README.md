# Blood Experiments

A sandbox repository for testing, evaluating, and building standalone experiments and apps in the [Blood](https://github.com/anomalyco/blood) programming language.

## Repository Architecture

Every experiment or app lives in its own top-level folder and is **completely standalone** (its own `package.blood`, `package.lock`, tests, `assets/` screenshots, and `README.md` with a build/memory/size report — no root `workspace.blood` and no cross-experiment coupling).

```text
.
├── .agents/skills/blood/   # Official Blood skill & references for coding agents
├── AGENTS.md               # Agent instructions and standalone repo conventions
├── .gitignore              # Ignores Blood stores, native artifacts, and env noise
└── git-browser/            # Dual Metal GPU GUI + Terminal UI Git repo browser
    ├── assets/             # App-local Retina GPU screenshots
    └── README.md           # Features, screenshots, and build/memory/size report
```

## Experiments

| Folder | Description | Release Size | Build Time | Peak RSS / Benchmark | Report & Screenshots |
|---|---|---|---|---|---|
| [`git-browser/`](git-browser/README.md) | Dual Metal GPU GUI + TUI Git browser (`pkg/ui`, `pkg/tui`, `pkg/git`, `pkg/diff`, `pkg/syntax`, `pkg/fuzzy`, `pkg/verify`) | **3.75 MiB** dual (**2.46 MiB** TUI / **3.05 MiB** GUI) | **4.85 s** release / **2.46 s** dev / **69 ms** `check` | **4.8 MiB** CLI; **100.7 MiB** RSS & **592 ms** loading `gitui` (2,633 commits) + 4× Retina PNGs | [README & Report](git-browser/README.md) |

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
