# r5-18 — CorePair docs sync

## Scope
- Updated: `docs/COREPAIR.md`
- Not touched: other docs
- Source of truth (code): `corepair-server/src/routes/{health,mobile,mcp,ws,mod,auth,pairing,util}.rs`, `corepair-server/src/{main,state,models,error}.rs`

## Changes (docs synced to code)

### Endpoints / responses
- `/health` (`GET`): `{status:"ok", service:"corepair-server", version, time(UTC), uptime_seconds, auth_mode, supabase_configured, stats{agents_total,agents_online,sessions,pending_device_codes}}`.
- `/version` (`GET`): `{name:"corepair-server", version}`.
- `/info` (`GET`): `{name,version,time,uptime_seconds,auth_mode,supabase_configured,endpoints{...}, mcp{endpoint,protocol_version:"2024-11-05",methods,tools}, stats{users,sessions,pending_device_codes,agents_total,agents_online}}`.
- `/mobile` (`GET`): serves embedded `static/mobile.html`; response headers `Cache-Control: no-store, no-cache, must-revalidate`, `X-Content-Type-Options: nosniff`.

### MCP (`POST /mcp`, JSON-RPC 2.0)
- Request must be JSON object; `jsonrpc` if present must be `"2.0"`. `id` normalized (string trimmed/max 128, number, or null).
- `method` required, trimmed, max 64 chars, allowed `[A-Za-z0-9_./-]`. Invalid method: notification -> `{"ok":true,"ignored":"invalid_method"}` (result), request -> error `-32600`.
- Auth: no bearer = anonymous allowed. If bearer provided, it must resolve to valid user session (local/supabase) OR valid paired agent token; otherwise error `-32001` (`invalid_token` / "Invalid or expired Authorization token"). Notifications with bad token return result `{ok:false,error:"invalid_token"}`.
- Methods: `initialize` (protocolVersion `2024-11-05`, serverInfo name/version, capabilities.tools.listChanged=false), `notifications/initialized` (`{ok:true}`), `ping` (`{ok:true,pong:true,time,service}`), `tools/list`, `tools/call`. Unknown method: notification -> ignored ok, request -> `-32601`.
- `tools/call` params must be object/null; tool name required (max 64). Tools: `ping`, `get_server_info`, `server_status`, `list_agents`, `get_agent`, `create_pair_code`, `get_pair_status`, `revoke_agent`.
- Owner check: `list_agents|get_agent|revoke_agent` require caller == authenticated User (owner bearer session token); else tool error `unauthorized` ("Owner Authorization token is required for this tool"). Agent token / anonymous not sufficient.
- Tool errors returned as tool result (`isError:true`, content text `"code: message"`, `structuredContent{error,message}`); unknown tool -> JSON-RPC `-32602`.

### WebSocket (`GET /ws`)
- Upgrade with `max_message_size`/`max_frame_size` = 16KB. On connect sends hello `{type:"hello",service:"corepair-server",version,time,message:"Connect to CorePair WS (stub)"}`.
- Client messages: JSON object text only. Supported `type`: `hello`, `ping`, `close`.
- `hello` -> `hello_ack` `{type:"hello_ack",ok:true,service,version,time,message:"CorePair WebSocket ready"}` (+ echoes `client_version`/`client_name` if non-empty strings, trimmed to 64 chars).
- `ping` -> `pong` `{type:"pong",ok:true,time,service}`.
- `close` -> `goodbye` then server closes `1000` "client requested close".
- Unknown type -> error `unknown_message_type` (lists supported_types) then close `1008`. Invalid JSON/non-object/missing/invalid type -> error + close `1003`. Text too large -> `payload_too_large` error (connection continues). Idle timeout 120s -> error `idle_timeout` + close `1001`. Max 256 messages/connection -> close `1008`.
- No auth/rate-limit in WS handler (state not used).

### Rate limit / owner-token checks (HTTP)
- 429 mapping (`ApiError::TooManyRequests`): `rate_limited` (+ limit codes `user_limit_reached|session_limit_reached|agent_limit_reached`). Also global 413 `payload_too_large` (64KB body limit), 405, 404, 400 malformed JSON.
- Fixed-window in-memory limiter (`MAX_RATE_LIMIT_KEYS=20000`, overflow evicts oldest). Limits: register `10/h` per email; login `20/10min` per email; pair device-code create `20/10min` per user (returns JSON `status:"rate_limited"` with `retry_in_seconds`, not 429); pair confirm `30/10min` per code (429 on exceed); pair poll `120/10min` per device_code (429 on exceed).
- Owner/token checks: `/api/v1/auth/me|logout|refresh` require valid bearer user token. `/api/v1/pair/device-code` + `/confirm` require authenticated user. `/api/v1/agents*` list/get/delete require authenticated user and ownership enforcement in state; `/api/v1/agents/heartbeat` requires agent bearer token. MCP tool owner checks as above.

### Auth local/supabase (env)
- Startup reads `SUPABASE_URL` + `SUPABASE_PUBLISHABLE_KEY` (or `SUPABASE_ANON_KEY`); both required + valid URL to enable Supabase. Otherwise local mode.
- `GET /api/v1/auth/config` exposes `{mode:"local"|"supabase", supabase_configured, supabase_url, supabase_publishable_key}`.
- Local: in-memory users/sessions, password stored plaintext (MVP), session token `cp_sess_<uuid>`, TTL 24h (defensive expiry), register/login rate-limited. Supabase: register/login/refresh/logout/me proxied to Supabase GoTrue; bearer token validated via Supabase.

## Notes
- Facts taken from code only; no other docs changed. No git commit.