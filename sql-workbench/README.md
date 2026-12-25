# sql-workbench

A standalone dual-frontend **Local SQLite + Parquet + CSV Workbench** built in [Blood](https://github.com/anomalyco/blood), pairing a **native Metal/GPU desktop GUI** (`pkg/ui`) and a **full-screen 24-bit truecolor Terminal UI** (`pkg/tui`) over a single shared Elm/TEA core, pure-Blood SQLite 3 database engine (`pkg/bsqlite`), exact financial decimals (`pkg/decimal`), RFC 4180 CSV/TSV codec (`pkg/csv`), and Parquet metadata/stats inspector (`pkg/parquet`).

## Screenshots

### Native Metal GPU GUI (`--screenshot`, Retina 2x)

#### Query & Grid — Dark TablePlus IDE + Electric Indigo
![Edge-to-edge TablePlus-style SQL Data-IDE with full-bleed macOS titlebar, live interactive multiline syntax-highlighted SQL editor, razor-sharp 1pt splitters, spreadsheet grid with vertical column rules and proportional scrollbar, and sticky exact pkg/decimal status bar](assets/gui-query-dark.png)

#### Analytics Charts — Dark IDE + Solar Amber
![Analytics Charts tab in Solar Amber accent with 4 KPI cards, smooth GPU vector cubic Bézier 12-month revenue area chart, spring-animated category bars, and radial telemetry donut](assets/gui-charts-amber.png)

#### Light Native Data-IDE — Light Mode + Mint Emerald
![Light Apple-native TablePlus Data-IDE with Mint Emerald accent on Query & Grid showing exact decimal Revenue by Category aggregation and proportional scrollbar](assets/gui-light-emerald.png)

#### Theme & Accent Studio — Dark IDE + Blood Crimson
![Native IDE Theme & Accent Studio modal with Dark/Light switcher and 6 live accent presets with Blood Crimson active](assets/gui-theme-studio.png)

### Terminal UI (`--tui`, captured from 24-bit truecolor `--tui-dump`)

#### TUI Query & Grid — Dark + Electric Indigo
![Terminal UI Query & Grid tab in Dark mode with Electric Indigo accent, SQLite HashJoin timing, exact decimal total, syntax-highlighted SQL, and aligned Result Grid](assets/tui-query.png)

#### TUI Schema & DDL Inspector — Dark + Arctic Cyan
![Terminal UI Schema tab in Dark mode with Arctic Cyan accent, column constraints ([PK], [NOT NULL], [EXACT DECIMAL]), and syntax-highlighted CREATE TABLE DDL](assets/tui-schema.png)

## Highlights

- **100% shared core (`model.blood`, `engine.blood`, `state.blood`)**:
  - **Real SQLite 3 engine (`pkg/bsqlite`)**: Opens any local `.db`/`.sqlite` file — or launches with zero arguments into an auto-seeded **380-row e-commerce & telemetry database** (`customers` 40 rows, `products` 24 SKUs, `orders` 220 rows across 12 months, `telemetry_metrics` 96 samples, plus view `v_monthly_revenue`) with 8 built-in analytical SQL presets and real `bsqlite.Plan` + microsecond execution timing.
  - **Exact financial arithmetic (`pkg/decimal`)**: Financial columns (`unit_price_dec`, `tax_dec`, `total_dec`, `lifetime_spend_dec`, `total_revenue`, etc.) are parsed and aggregated via `decimal.Decimal` (`HalfEven` rounding, zero IEEE-754 floating-point penny drift).
  - **RFC 4180 CSV & TSV (`pkg/csv`)**: Live preview, delimiter toggle (`v`), disk export (`e`), and transactional CSV/TSV import directly into SQLite tables.
  - **Parquet metadata & column stats (`pkg/parquet`)**: Inspects `.parquet` footer schema (`PhysicalType`, `RepetitionType`, row groups, total rows) and exact per-column min/max/null counts (`parquet.read_metadata_slice` + `parquet.stats_column_slice`).
  - **SQL syntax highlighting & Fuzzy Jump (`pkg/syntax`, `pkg/fuzzy`)**: Full SQL/DDL tokenization across both frontends plus instant fuzzy jump (`/` or `⌘P`) across all tables, `table.column` entries, and SQL presets.
- **Synchronized Dark/Light Theming & Live Accent Studio**:
  - Instant Dark Obsidian / Light Porcelain switching (`T`) and **6 live accent presets** (`t` to cycle, `p` or the toolbar swatch pill to open **Theme & Accent Studio**): **Electric Indigo**, **Mint Emerald**, **Blood Crimson**, **Solar Amber**, **Arctic Cyan**, and **Neon Rose**.
- **Two frontends in one binary (`main.blood`)**:
  - **GUI (`gui_app.blood`)**: Distinct **edge-to-edge TablePlus / DataGrip Data-IDE** with full-bleed macOS unified titlebar (`ui.SurfaceMode.Standard { unified_toolbar: true }` + `84pt` left traffic-light inset), **live interactive multiline syntax-highlighted SQL editor** (`View.on_input` — click to focus, type multi-line SQL with live `pkg/syntax` coloring, arrow/Home/End cursor navigation, `⌘Enter` to execute against SQLite), razor-sharp `1pt` draggable splitters, high-density spreadsheet grid with vertical column dividers & proportional vertical scrollbar, sticky bottom Status & Exact Decimal Aggregation Bar, GPU vector `v.canvas` smooth cubic Bézier charts & radial telemetry donut, and Retina 2x headless PNG capture (`--screenshot`).
  - **TUI (`tui_app.blood`)**: Full-screen 24-bit truecolor retained-frame terminal UI with a non-blocking background SQLite/CSV/Parquet worker (`scope`/`fork` + `std.sync.Channel` + `terminal.WakeChannel`), resizable split pane (`<`/`>`), Unicode block charts, syntax-highlighted SQL & DDL, and headless 24-bit ANSI capture (`--tui-dump`).
- **Formal verification & tests (`verify_tests.blood`)**:
  - Exhaustive BFS state-space model checking (`verify.spec.explore` with deadlock checking), Tarjan SCC temporal liveness (`Spec.liveness`), formal conformance replay against the real `sql_workbench.state.reduce` (`Spec.conform`), fail-first mutation gate (`verify.breaks`), **420 property-based testing trials** (`verify.property` on RFC 4180 CSV round-trip, exact `pkg/decimal` summation vs integer cents, and splitter drag/nudge invariants), `ensures` postconditions, `@budget(max_heap_allocs: 0)` zero-alloc verification, real temporary SQLite DB E2E (seed + JOIN/GROUP BY + decimal sum + CSV export/re-import + Parquet guard), and headless `ui.FakeShell` + `tui.TestApp` tests.

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`macos-arm64`, Apple Clang 21, `blood 0.0.23`, release builds optimized by default):

### Toolchain & Test Loop Times

| Command | Time | Result |
|---|---|---|
| `blood check` (warm) | **118.8 ms** | `ok: check` (full type, ownership & effect verification) |
| `blood lint` | **106.2 ms** | `ok: 0 lint findings` across all modules |
| `blood test` (all 10 tests) | **7.5 s** | `passed=10 failed=0 skipped=0 refused=0` (BFS model check, Tarjan liveness, real reducer conformance, mutation gate, 420 PBT trials, zero-alloc budget, real SQLite E2E, live multiline SQL editor editing/execution, headless GUI & TUI tests) |

### Build Times & Executable Sizes

| Target Entrypoint | Profile | Build Time | Executable Size | Contents |
|---|---|---|---|---|
| `sql_workbench.tui.main` | Release (`blood build`) | **22.75 s** | **6.56 MiB** (`6,875,403 B`) | TUI + `bsqlite` + `sql` + `parquet` + `csv` + `decimal` + `syntax` + `fuzzy` |
| `sql_workbench.gui.main` | Release (`blood build`) | **17.27 s** | **7.21 MiB** (`7,556,075 B`) | Metal GPU GUI + `bsqlite` + `sql` + `parquet` + `csv` + `decimal` + `syntax` + `fuzzy` |
| `sql_workbench.main` | Release (`blood build`) | **20.30 s** | **7.84 MiB** (`8,219,671 B`) | **Unified Dual GUI + TUI** in one native binary |
| `sql_workbench.main` | Dev (`blood build --dev`) | **1.77 s** | **16.63 MiB** (`17,442,499 B`) | Unoptimized `-O0` debug build |

### Runtime Latency & Memory Usage (`/usr/bin/time -l`, Release Binary)

| Workload | Wall Time | Max RSS | Peak Memory Footprint |
|---|---|---|---|
| CLI `--help` startup | **191.7 ms** | **4.88 MiB** (`5,111,808 B`) | **1.72 MiB** (`1,802,600 B`) |
| 2× 24-bit ANSI TUI frames (`--tui-dump`, 380-row SQLite DB load + JOIN query + schema) | **39.8 ms** | **11.02 MiB** (`11,550,720 B`) | **3.11 MiB** (`3,260,800 B`) |
| 4× Retina 2x (2760×1720) Metal GPU PNG renders (`--screenshot`, full DB + charts + frosted modal) | **523.8 ms** | **101.83 MiB** (`106,774,528 B`) | **93.34 MiB** (`97,878,760 B`) |

> **Note on GPU memory:** The headless Retina 2x Metal surface renders at `2760×1720` BGRA (~19 MiB per framebuffer + PNG encode buffer + Metal driver textures), whereas the full SQLite + TUI workload stays at **3.11 MiB peak memory footprint**.

## Running

Run commands from inside `sql-workbench/`:

```sh
# Launch native Metal GPU GUI with the built-in 380-row demo database
blood run

# Launch against a local SQLite database, CSV/TSV file, or Parquet file
blood run -- /path/to/database.db
blood run -- /path/to/data.csv
blood run -- /path/to/dataset.parquet

# Launch full-screen 24-bit truecolor Terminal UI
blood run -- --tui
blood run -- --tui /path/to/database.db

# Or invoke either frontend entrypoint directly
blood run sql_workbench.gui.main
blood run sql_workbench.tui.main

# Capture 4 headless Retina 2x Metal GPU screenshots
blood run -- --screenshot /tmp/shots

# Capture 2 headless 24-bit truecolor ANSI TUI frames
blood run -- --tui-dump /tmp/tui-shots

# Show CLI help
blood run -- --help
```

## Testing & Verification

```sh
blood check
blood lint
blood test
blood build -o /tmp/sql-workbench
```

## Keybindings (Shared Across GUI & TUI)

| Key | Action |
|---|---|
| `1` – `4` | Switch tabs: Query & Grid, Schema, Analytics Charts, CSV Export |
| `j` / `k` / `↑` / `↓` | Move row or table selection (`g` / `G` / `PgUp` / `PgDn` fast jump) |
| `r` / `⌘Enter` | Execute active SQL query |
| `h` / `l` / `←` / `→` | Scroll grid columns horizontally (TUI) |
| `v` / `e` | Toggle RFC 4180 CSV ↔ TSV delimiter / Write export file to disk |
| `t` / `T` / `p` | Cycle accent preset / Toggle Dark ↔ Light mode / Open Theme & Accent Studio |
| `/` or `⌘P` | Open global Fuzzy Jump (tables, `table.column`, SQL presets) |
| `<` / `>` / `{` / `}` | Resize sidebar / SQL editor split (or drag Liquid-Glass handles in GUI) |
| `?` | Toggle keyboard shortcuts help |
| `Esc` / `q` | Close modal or toast / Quit |
