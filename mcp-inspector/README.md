# `mcp-inspector` — Blood `0.0.30` Native GUI + TUI MCP `2026-07-28` Protocol Debugger & Conformance Lab

A standalone [Blood](https://github.com/anomalyco/blood) `0.0.30` application exercising Blood's `v0.0.27`–`v0.0.30` **Model Context Protocol (`2026-07-28`)** package suite, **AWS-LC Crypto & TLS 1.3** (`crypto.awslc.Live` HMAC-SHA256 + ECDSA P-256 + RSA-2048 PSS/PKCS1v15, `tls.awslc.Live`), **native macOS Metal GPU GUI** (`pkg/ui` + `ui.tokens` + `motion` + `syntax`), **24-bit truecolor TUI** (`pkg/tui` + `pkg/terminal`), and **formal model checking** (`pkg/verify`).

> **Pre-alpha notice:** Blood is early pre-alpha with no backward-compatibility guarantees before 1.0, and its cryptography/TLS packages are unaudited — do not use for production security.

---

## Screenshots (Retina 2x Metal GPU)

### 1. Session & Tools (`mcp`, `mcp.client`, `mcp.testing`) — Dark Theme
Live `2026-07-28` Modern-era session, tool catalog (`echo`, `math_eval`, `sys_health`, `inspect_json`), interactive execution output, and reverse-chronological syntax-highlighted JSON-RPC 2.0 wire trace.

![Session & Tools — Dark](assets/01-session-tools-dark.png)

### 2. OAuth 2.1 Discovery (`mcp.oauth`) — Dark Theme
Interactive Resource URL selector with live RFC 9728 `protected_resource_metadata_candidates`, HTTP `401`/`403 WWW-Authenticate` challenge parsing, PRM + Authorization Server metadata validation, CIMD/DCR/Pre-Registered client selection, PKCE `S256` derivation, and RFC 8707 authorization URL construction.

![OAuth 2.1 Discovery — Dark](assets/02-oauth-discovery-dark.png)

### 3. Tasks, Events, Skills & AWS-LC Crypto (`mcp.tasks`, `mcp.events`, `mcp.skills`, `crypto.awslc`) — Dark Theme
Live `mcp.tasks.Store` & `encode_detailed_task` wire inspection, `mcp.events.Catalog` + `EventDeduper` + `HeartbeatTracker`, real **AWS-LC HMAC-SHA256** webhook signing & verification (`mcp.events.sign_webhook` / `verify_webhook` under `crypto.awslc.Live`, testing valid, multi-signature key rotation, tampered body rejection, and expired timestamp rejection), live **AWS-LC ECDSA P-256 & RSA-2048 (PSS + PKCS1v15)** asymmetric signing/verification probes (`crypto.p256` / `crypto.rsa` — unaudited pre-alpha lab probe), and SHA-256 verified `mcp.skills.Registry` manifests.

![Tasks, Events, Skills & AWS-LC — Dark](assets/03-tasks-events-awslc-dark.png)

### 4. Streamable HTTP, AWS-LC TLS 1.3 & Stdio (`mcp.http`, `tls.awslc`, `mcp.process`) — Light Theme
Live sans-I/O `mcp.http.Server` exchanges (`EraPolicy.Dual`, `OriginPolicy.LoopbackOnly`, `HeaderPolicy.Strict`, `with_session`, `request_id`, `close_session` — covering `200` Modern `server/discover`, `200` Modern `tools/call`, `403` cross-origin DNS rebinding block, `200` Legacy `2025-11-25` session minting advertising `resources.subscribe: true`, and `404` post-`close_session` rejection), live **AWS-LC TLS 1.3** ClientHello emission (`tls.awslc.Live`) + `tls.ServerConfig.validate` guard, and validated `mcp.process.Config` (with live Docker MCP Toolkit stdio connectivity).

![Streamable HTTP & TLS 1.3 — Light](assets/04-http-tls-light.png)

### 5. Resources, Prompts & `2026-07-28` Subscriptions (`mcp`, `mcp.client`) — Dark Theme
Live `resources/list`, `resources/read` (displaying `CachePolicy` TTL/scope and `_meta`), `prompts/list`, `prompts/get`, and `2026-07-28` `subscriptions/listen` capability acknowledgment & push resource updates.

![Resources, Prompts & Subscriptions — Dark](assets/05-resources-prompts-dark.png)

---

## Architecture (Elm/TEA)

| File | Purpose |
|---|---|
| `package.blood` | Standalone package manifest with explicit capability edges (`Clock`, `Env`, `Fs`, `Net`, `Process`, `Random`, `Scheduler`, `Stdio`), `allow_ffi: true` for AWS-LC & GPU/TUI hosts, and `verify` test dependency. |
| `model.blood` | Pure immutable view models, `InspectorTab` (5 tabs), `ThemeMode` (`Dark`/`Light`), `WireEntry`, `AppState`, and `@derive(Copy)` Elm `Msg`. |
| `engine.blood` | Live MCP `2026-07-28` server/client engine (`mcp.testing.Pair`, `mcp.http.Server`, `mcp.stdio.Runner`, `mcp.process.connect`), `mcp.oauth`, `mcp.tasks`, `mcp.events` + `crypto.awslc.Live`, `mcp.skills`, and `tls.awslc.Live` readiness probe. |
| `state.blood` | Pure Elm/TEA `reduce(mut s, move msg)` shared across GUI, TUI, and formal tests, plus zero-allocation index stepping. |
| `gui_app.blood` | Native macOS Metal GPU GUI (`ui.SurfaceMode.Standard { unified_toolbar: true, ... }` with `sh.set_traffic_light_inset` + `sh.titlebar_insets()` dynamic clearance and `ui.PointerCursor.Pointer`), native `ui.Alert` (`sh.show_alert`) for session/wire reset, `syntax`-highlighted JSON wells, and headless Retina 2x `--snap`/`--audit` capture. |
| `tui_app.blood` | Interactive 24-bit truecolor Terminal UI (`pkg/tui` + `pkg/terminal`) sharing all 5 tabs and keybindings, plus `--tui-snap <DIR>`. |
| `main.blood` | Unified CLI dispatcher (`--gui`, `--tui`, `--tui-snap`, `--selftest`, `--stdio-probe`, `--stdio-server`, `--list-scenes`, `--snap`, `--audit`, `--help`). |
| `verify_tests.blood` | Formal `pkg/verify` BFS model checking, Tarjan SCC liveness proof, real `mcp.tasks.Store` conformance replay, `verify.breaks` mutation gate, `@budget(max_heap_allocs: 0)` test, per-package integration tests, and headless `ui.Tape` UI test. |

---

## Running & Testing

All commands are run from inside `mcp-inspector/` (with `$HOME/.blood/bin` on `PATH`):

```bash
export PATH="$HOME/.blood/bin:$PATH"
cd mcp-inspector

# Static check, lint, and full verification/test suite (15 tests)
blood check
blood lint
blood test

# Build release binary
blood build --release -o /tmp/mcp-inspector-release

# Launch native macOS Metal GPU GUI (default)
/tmp/mcp-inspector-release

# Launch interactive 24-bit Terminal UI
/tmp/mcp-inspector-release --tui

# Run live in-memory MCP 2026-07-28 + OAuth + AWS-LC Crypto/TLS conformance report
/tmp/mcp-inspector-release --selftest

# Spawn a real child MCP stdio server over OS pipes (mcp.process.connect + mcp.stdio.Runner)
/tmp/mcp-inspector-release --stdio-probe /tmp/mcp-inspector-release

# Headless Retina 2x Metal GPU visual audit & 24-bit TUI ANSI snapshots
/tmp/mcp-inspector-release --list-scenes
/tmp/mcp-inspector-release --audit /tmp/mcp-inspector-audit
/tmp/mcp-inspector-release --snap /tmp/out.png --scene http-tls-light --theme light --size 1380x860
/tmp/mcp-inspector-release --tui-snap /tmp/mcp-inspector-tui
```

### Shared Keyboard Shortcuts (GUI & TUI)
- `1`–`5` / `Tab`: Switch between the 5 Inspector tabs
- `j` / `k` / `↑` / `↓`: Move selection in the active panel
- `Enter` / `Space`: Trigger active tab primary action (Execute Tool, Read Resource, Cycle OAuth Preset, Re-Sign AWS-LC Webhook, Re-Run HTTP/TLS Probes)
- `T`: Toggle Dark / Light theme
- `R`: Reset MCP session & wire trace (presents native macOS `ui.Alert` confirmation sheet in GUI)
- `?` / `Esc` / `q`: Help / Dismiss / Quit

---

## Formal Verification & Test Coverage (15 / 15 Passing)

1. **`formal verification: BFS explore, Tarjan SCC liveness, and real mcp.tasks.Store conformance`**: Exhaustive BFS over all 7 reachable MCP session+task states, Tarjan SCC weak-fairness liveness (`Working`/`InputRequired ~> Terminal`), and full edge-by-edge conformance replay against the real `mcp.tasks.Store`.
2. **`mutation gate: verify.breaks catches terminal task state mutation bug`**: Verifies that a planted terminal-state reopening bug is deterministically caught.
3. **`budget_zero_heap_alloc_hot_path` (`@budget(max_heap_allocs: 0)`)**: Verifies zero heap allocations across navigation clamping, `mcp.tasks.Status.can_transition`, `mcp.events.verify_webhook_timestamp`, and `mcp.client.is_http_token`.
4. **`reducer_conformance_all_tabs_and_reset`**: Verifies Elm reducer invariants across all 5 tabs, theme toggles, live tool calls, and `ui.Alert` reset cancel/confirm flows.
5. **Per-package integration tests**: `mcp` + `mcp.client` + `mcp.testing`, `mcp.oauth`, `mcp.tasks`, `mcp.events` + `crypto.awslc.Live` (HMAC-SHA256 + `v0.0.29` ECDSA P-256 & RSA-2048 PSS/PKCS1v15 sign/verify/tamper-rejection), `mcp.skills`, `mcp.http` (`EraPolicy.Dual` + `with_session` + `request_id` + `403` Origin guard + `2025-11-25` `resources.subscribe: true` + `mcp.http.Server.close_session` lifecycle), `tls` + `tls.awslc.Live` (`218B` TLS 1.3 ClientHello + `ServerConfig.validate`), `mcp.process.Config`, and headless `ui.Tape` rendering/navigation.

---

## Build Times, Memory Usage & Executable Size Report

Measured on Apple Silicon (`Darwin arm64`) with **Blood `0.0.30`** (`#76630ce8`) using `/usr/bin/time -l`:

| Command / Mode | Wall Time | Peak RSS (`/usr/bin/time -l`) | Result / Artifact |
|---|---:|---:|---|
| `blood check` | `0.18 s` | `33.6 MiB` (`35,192,832 B`) | `ok: check` |
| `blood lint` | `0.11 s` | `33.0 MiB` (`34,570,240 B`) | `ok: 0 lint findings` |
| `blood test` (uncached) | `4.30 s` | `755.8 MiB` (`792,543,232 B`) | `15 passed, 0 failed` |
| `blood build --dev` | `6.91 s` | `435.5 MiB` (`456,605,696 B`) | `12.19 MiB` (`12,781,822 B`) |
| `blood build --release` (warm) | `0.30 s` | `43.1 MiB` (`45,236,224 B`) | `6.28 MiB` (`6,583,842 B`) |
| `mcp-inspector --selftest` (release) | `0.21 s` | `15.4 MiB` (`16,105,472 B`) | Full MCP + OAuth + AWS-LC HMAC/P-256/RSA/TLS 1.3 pass |
| `mcp-inspector --audit` (5× Retina 2x GPU PNGs) | `1.55 s` | `97.4 MiB` (`102,137,856 B`) | 5 verified 2760×1720 Retina 2x PNGs |
