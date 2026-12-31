# R4-86 — Tests hygiene (corepair-server/tests)

## Scope
- `corepair-server/tests/api_integration.rs`
- `corepair-server/tests/api_more_integration.rs`
- `corepair-server/tests/api_wave45_limits.rs`
- `corepair-server/tests/api_ws_mcp_integration.rs`

No changes in `src/`. No git commit.

## What was checked

### Independence (own port/server per test)
- All 4 files spawn a fresh server process per test via `TestServer::start()` / `start_with_env()`.
- Each start picks an ephemeral port with `TcpListener::bind("127.0.0.1:0")` (`pick_free_port()`), then passes it via `COREPAIR_PORT`.
- Env is isolated for local-auth mode in tests (`SUPABASE_URL` / `SUPABASE_ANON_KEY` removed; `RUST_LOG=warn`).
- `Drop` kills/waits the child process. No shared mutable state between tests.

### Names
- Test names are descriptive and reflect the asserted behavior/contract (auth errors, rate limits, WS/MCP handshake, validation, etc.).
- Minor hygiene rename in `api_ws_mcp_integration.rs`: local variable `stream: WsConn` -> `conn` in WS tests to match the actual type and the helper parameter naming (`conn`). No test meaning changed.

### Sleeps
- No gratuitous `sleep` calls.
- Only sleeps present are readiness-poll backoff (`tokio::time::sleep(Duration::from_millis(100))`) inside `wait_ready()` loops and one retry backoff in `api_ws_mcp_integration.rs` when the spawned server exits early / is not ready. These are necessary for polling/retry, not arbitrary test delays.

## Change made
- `corepair-server/tests/api_ws_mcp_integration.rs`: renamed `stream` -> `conn` for `WsConn` locals in `ws_handshake_hello_ping_and_close` and `ws_unknown_message_type_returns_error` (clarity only).

## Not changed (intentional)
- Did not consolidate duplicated test helpers across files (each integration test file is a separate crate; consolidating would be a structural refactor beyond hygiene).
- Did not remove/merge overlapping WS-no-upgrade coverage between `api_more_integration.rs` and `api_ws_mcp_integration.rs` (would change coverage).
- Did not alter assertions, endpoints, payloads, or expected status/error codes.

## Verification
Ran from `corepair-server/`:

```
cargo test --tests
```

Result: **green**.
- `api_integration.rs`: 12 passed, 0 failed
- `api_more_integration.rs`: 9 passed, 0 failed
- `api_wave45_limits.rs`: 8 passed, 0 failed
- `api_ws_mcp_integration.rs`: 11 passed, 0 failed
- unit tests: 0 (none)

Total: 40 passed, 0 failed.

## Note (observed, pre-existing)
- During one full run I observed a transient startup flake in `api_integration.rs` (`cors_allowlist_restricts_to_configured_origin` panicked with "server did not become ready" on one port). Re-running the test/suite passed. I did not modify this because it was outside the requested hygiene scope and not caused by my change; `api_ws_mcp_integration.rs` already contains a small ready-retry pattern for the same class of port/startup race.
