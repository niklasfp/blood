# Blood Experiments

A repository for testing and building standalone experiments and apps in the [Blood](https://github.com/anomalyco/blood) programming language.

## Structure

Each experiment or app lives in its own top-level folder and is completely standalone (its own `package.blood`, tests, and `README.md` — no root `workspace.blood`).

```text
.
├── .agents/skills/blood/   # Official Blood skill for coding agents
├── AGENTS.md               # Agent guidelines and repo conventions
└── <experiment-name>/      # Standalone Blood project (blood new <experiment-name>)
```

## Getting Started

Make sure Blood is on your `PATH`:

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

Before finishing changes in an experiment:

```sh
blood check
blood lint
blood test
```

## Updating Blood

```sh
blood update
```
