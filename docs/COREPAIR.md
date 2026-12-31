# CorePair

CorePair — серверная часть системы CoreIDE для pairing-потоков, auth, MCP-инструментов и базовой проверки связи через local-first контур.

> **Статус:** MVP (in-memory, dev/local-first).
> **Дата сверки с кодом:** 2026-12-31
> **Код-источники фактов:** `corepair-server/src/routes/*`, `corepair-server/src/{main,state,models,error}.rs`, `corepair-server/static/mobile.html`, `android/app/src/main/java/com/coreide/corepair/data/CorePairApi.kt`

Документация синхронизирована с текущим кодом (без выдуманных production-гарантий).

---

## 1. Роль CorePair в системе

- **CoreIDE (desktop)** — local-first IDE-приложение (отдельная Rust/desktop часть в этом репо).
- **CorePair server** — HTTP API + MCP endpoint + WebSocket stub + отдача mobile web-страницы.
- **Mobile web (`/mobile`)** — статическая HTML-страница, отдается самим сервером.
- **Android companion** — отдельный клиент (Kotlin/Compose), работающий через HTTP API CorePair.
- **MCP/agents** — внешний доступ к части операций через JSON-RPC (`/mcp`).

---

## 2. Что реализовано сейчас (по коду)

### Реализовано
- Auth: local in-memory режим и Supabase-режим (выбор по env при старте).
- Pairing flow: `device-code -> confirm -> poll`, heartbeat агента, список/получение/отзыв агентов.
- HTTP API (`/api/v1/*`) + системные endpoints (`/health`, `/version`, `/info`, `/mobile`).
- MCP endpoint `POST /mcp` (JSON-RPC 2.0, методы `initialize`, `notifications/initialized`, `ping`, `tools/list`, `tools/call`).
- WebSocket endpoint `GET /ws` (hello/ping/close, hello_ack/pong/goodbye, таймаут/лимиты).
- Mobile web-страница `/mobile` (embedded static HTML).
- In-memory rate limiting для части auth/pairing операций; проверки bearer token/owner для защищенных операций.

### Ограничения MVP (факт)
- Хранилище in-memory (перезапуск = потеря состояния).
- Local auth хранит пароль в plaintext в памяти (только dev/MVP).
- WS без auth/rate-limit (stub).
- Нет полноценного RBAC/tenant isolation; owner-check только на уровне проверок в коде.

---

## 3. Конфигурация (env)

| Переменная | Назначение | По умолчанию / факт |
|---|---|---|
| `COREPAIR_PORT` | Порт HTTP сервера | `8787` (если пусто/не задано/некорректно — fallback; `0` запрещен) |
| `RUST_LOG` | Уровень логов tracing | `info,tower_http=info,axum::rejection=trace,corepair_server=debug` |
| `COREPAIR_CORS_ORIGINS` | CORS allowlist через запятую | пусто/`*`/нет валидных origin -> permissive CORS (`Any`) |
| `SUPABASE_URL` | URL Supabase проекта | нужен вместе с publishable/anon key для режима `supabase` |
| `SUPABASE_PUBLISHABLE_KEY` | Публичный Supabase key (предпочтительно) | используется для Supabase auth |
| `SUPABASE_ANON_KEY` | Legacy alias publishable key | используется, если publishable не задан |

Режим auth определяется при старте `AppState`:
- `supabase`, если заданы `SUPABASE_URL` и `SUPABASE_PUBLISHABLE_KEY`/`SUPABASE_ANON_KEY` и URL валиден.
- иначе `local`.

---

## 4. Компоненты и как взаимодействуют

### 4.1 CorePair server (`corepair-server/`)
- Axum router (`routes/mod.rs`): глобальный `DefaultBodyLimit` = 64KB.
- Маршруты: `/health`, `/version`, `/info`, `/mcp`, `/ws`, `/mobile`, `/api/v1/auth/*`, `/api/v1/pair/*`, `/api/v1/agents*`.
- Ошибки JSON: 400 (`bad_request`), 404 (`not_found`), 405 (`method_not_allowed`), 413 (`payload_too_large`), 429 (`too_many_requests`), 500 (`internal_error`), auth/validation ошибки через `ApiError`.

### 4.2 Mobile web (`corepair-server/static/mobile.html`)
- Отдается `GET /mobile` как embedded HTML (`include_str!`).
- Заголовки ответа: `Cache-Control: no-store, no-cache, must-revalidate`, `X-Content-Type-Options: nosniff`.

### 4.3 Android companion (`android/`)
- Отдельный HTTP-клиент к API CorePair (не использует `/mcp` и `/ws`).

### 4.4 Desktop
- Отдельный local-first контур; в этом документе фиксируется только контракт CorePair server.

---

## 5. Auth: local / supabase (по env)

### 5.1 Local mode (MVP)
- Включается, если Supabase не сконфигурирован.
- Пользователи/сессии в памяти (`HashMap`).
- Пароль хранится как plaintext в памяти (MVP/dev).
- Токен сессии: `cp_sess_<uuid hex>`.
- TTL сессии: 24 часа (`SESSION_TTL_HOURS=24`), есть defensive expiry-проверка при чтении.

### 5.2 Supabase mode
- Включается при валидных `SUPABASE_URL` + publishable/anon key.
- `register/login/refresh/logout/me` проксируются в Supabase GoTrue.
- Для защищенных local-операций с bearer token в Supabase-режиме токен резолвится через Supabase (`get_user`).

### 5.3 `GET /api/v1/auth/config`
Возвращает публичную конфигурацию auth:
```json
{
  "mode": "local|supabase",
  "supabase_configured": true,
  "supabase_url": "https://...",
  "supabase_publishable_key": "..."
}
```
(поля supabase могут быть `null` в local mode).

---

## 7. MCP (`POST /mcp`, JSON-RPC 2.0)

Реализация: `corepair-server/src/routes/mcp.rs` (без внешней MCP SDK-зависимости).

### Протокол / парсинг
- Принимается JSON object. Если поле `jsonrpc` присутствует — должно быть `"2.0"`.
- `id` нормализуется: string (trim, max 128), number, или `null` (неподдерживаемый тип -> `null`).
- `method` обязателен (string), trim, max 64 символа, допустимые символы: `[A-Za-z0-9_./-]`.
- Notification = запрос без `id`. Для notification ответ возвращается как JSON-RPC success с `id:null`.

### Auth (bearer token)
- Bearer token опционален.
- Если bearer token передан, он должен валидироваться как user session (local/supabase) ИЛИ как agent token. Иначе ошибка `-32001` (`invalid_token`, "Invalid or expired Authorization token"). Для notification при невалидном токене возвращается result `{ "ok": false, "error": "invalid_token" }`.
- Если token не передан — caller Anonymous (допустимо).

### Методы
- `initialize` -> `{ protocolVersion:"2024-11-05", serverInfo:{name:"corepair-server",version}, capabilities:{tools:{listChanged:false}} }`
- `notifications/initialized` -> `{ ok:true }`
- `ping` -> `{ ok:true, pong:true, time, service:"corepair-server" }`
- `tools/list` -> `{ tools:[...], server:{name,version} }`
- `tools/call` -> dispatch tool (см. ниже)
- Неизвестный method: notification -> `{ok:true, ignored:"<method>"}`; request -> `-32601 Method not found`.

### tools/call
- `params` должен быть object (или null/отсутствует -> `{}`); иначе `-32602`.
- `params.name` обязателен (string, trim, max 64).
- Инструменты: `ping`, `get_server_info`, `server_status`, `list_agents`, `get_agent`, `create_pair_code`, `get_pair_status`, `revoke_agent`.

Проверки owner-token (по коду):
- `list_agents`, `get_agent`, `revoke_agent` — **только owner user session** (`caller == User`). Для agent token / anonymous -> tool error `unauthorized` ("Owner Authorization token is required for this tool").
- Остальные инструменты (`ping/get_server_info/server_status/create_pair_code/get_pair_status`) не требуют owner-user в MCP handler (но операции pairing внутри state могут иметь свои ограничения/валидацию).

Поведение инструментов (факт):
- `ping` -> `{ok:true,pong:true,time,service}`.
- `get_server_info` -> name/version/protocol/auth_mode/supabase_configured/mcp_endpoint.
- `server_status` -> status/time/uptime_seconds + stats.
- `list_agents` -> список агентов (`agents`, `count`).
- `get_agent` -> требует `agent_id` (UUID).
- `create_pair_code` -> требует `device_name`, `platform` (строки, max 80); опционально `owner_user_id` (UUID, поле принимается, но owner-check на уровне state для создания кода идет по user context API; в MCP инструменте owner_user_id передается как аргумент create_device_code).
- `get_pair_status` -> требует `device_code` (валидируется формат/длина).
- `revoke_agent` -> требует `agent_id` (UUID).

Ошибки tools/call:
- Tool-level ошибки возвращаются как MCP tool result: `isError:true`, `content:[{type:"text",text:"<code>: <message>"}]`, `structuredContent:{error,message}`.
- Неизвестный tool -> JSON-RPC error `-32602` + `available` список.

## 8. WebSocket `/ws` (фактический протокол)

Реализация: `corepair-server/src/routes/ws.rs`.

### Параметры соединения
- `max_message_size = 16KB`, `max_frame_size = 16KB`.
- Idle timeout: 120s без сообщений -> отправка `{type:"error",error:"idle_timeout",...}` и close `1001` ("idle timeout").
- Лимит: max 256 сообщений на соединение -> close `1008` ("message limit exceeded").
- Auth/rate-limit в WS handler отсутствуют (`AppState` не используется).

### Сообщения (server -> client)
При подключении сервер сразу отправляет:
```json
{"type":"hello","service":"corepair-server","version":"<ver>","time":"<UTC>","message":"Connect to CorePair WS (stub)"}
```

### Сообщения (client -> server, JSON object, text)
Поддерживаемые `type`: `hello`, `ping`, `close`.

- `hello` -> `hello_ack`
  - Ответ: `{ "type":"hello_ack", "ok":true, "service":"corepair-server", "version":"<ver>", "time":"<UTC>", "message":"CorePair WebSocket ready" }`
  - Если переданы непустые строки `client_version` / `client_name`, сервер эхо-возвращает их (trim, max 64 chars) как `client_version`/`client_name`.

- `ping` -> `pong`
  - Ответ: `{ "type":"pong", "ok":true, "time":"<UTC>", "service":"corepair-server" }`

- `close` -> `goodbye` + close
  - Ответ: `{ "type":"goodbye", "ok":true, "time":"<UTC>", "service":"corepair-server", "message":"Bye" }`
  - Затем сервер закрывает соединение с кодом `1000`, reason `"client requested close"`.

### Ошибки/закрытия
- Unknown `type`: error `unknown_message_type` (`supported_types:["hello","ping","close"]`) + close `1008` `"unknown message type"`.
- Невалидный JSON: error `invalid_json` + close `1003`.
- Не-object JSON: error `invalid_payload` + close `1003`.
- Отсутствует/пустой/не-string `type`: error `missing_type`/`invalid_type` + close `1003`.
- Text слишком большой (`>16KB`): error `payload_too_large` (соединение не закрывается этим ответом).
- Ping/Pong frames на WS уровне: сервер отвечает `Pong` на `Ping`; входящий `Pong` игнорируется.

## 9. Rate limit (429) и owner-token проверки

### Rate limit (код)
- Реализация: in-memory fixed window (`state.rs`), ключ -> `{window_started_at,count}`.
- Очистка истекших buckets при проверках; `MAX_RATE_LIMIT_KEYS=20000` (при переполнении удаляются самые старые).
- HTTP ошибка rate limit: `429` + `{error:"rate_limited", message:"Too many requests. Please try again later"}` (также 429 для `*_limit_reached`).

Применение:
- `POST /api/v1/auth/register`: `10 / 3600s` на email (`register:{email}`) -> 429.
- `POST /api/v1/auth/login`: `20 / 600s` на email (`login:{email}`) -> 429.
- `POST /api/v1/pair/device-code`: `20 / 600s` на user (`device_code_create:{user_id}`) -> **не 429**, а JSON `status:"rate_limited", retry_in_seconds`.
- `POST /api/v1/pair/confirm`: `30 / 600s` на нормализованный `user_code` (`pair_confirm:{code}`) -> 429.
- `POST /api/v1/pair/poll`: `120 / 600s` на нормализованный `device_code` (`pair_poll:{code}`) -> 429.
- `/mcp`: отдельного endpoint rate-limit в handler нет (есть только проверки валидности/owner внутри tools/state).
- `/ws`: rate-limit нет.

### Owner-token / auth проверки (код)
- `Authorization: Bearer <token>` парсится из header; длина токена ограничена (`MAX_BEARER_TOKEN_LEN=4096`).
- `/api/v1/auth/me`, `/api/v1/auth/logout`, `/api/v1/auth/refresh`: требуют валидный user token (local session или Supabase user token).
- `/api/v1/pair/device-code`, `/api/v1/pair/confirm`: требуют аутентифицированного user (owner context из bearer token).
- `/api/v1/agents` (list/get/delete): требуют user bearer token; операции фильтруются/проверяются по owner в state.
- `/api/v1/agents/heartbeat`: требует agent bearer token.
- `/mcp`: bearer опционален; если передан — должен быть валидным user session или agent token. Для tools `list_agents/get_agent/revoke_agent` дополнительно требуется caller=User (owner session token).

## 10. Mobile web / Android companion (кратко)

- Mobile web: `GET /mobile`, статический embedded UI (`corepair-server/static/mobile.html`) для pairing/проверки API; отдается с no-store/nosniff.
- Android: `android/` (Kotlin/Compose, Retrofit), использует HTTP API (`/api/v1/*`, `/health`); не использует `/mcp` и `/ws` как транспорт.

## 11. Быстрый старт (dev)

### CorePair server
```powershell
cd corepair-server
$env:COREPAIR_PORT="8787"
# optional: $env:SUPABASE_URL="..." ; $env:SUPABASE_PUBLISHABLE_KEY="..."
cargo run
```

Проверка:
```powershell
curl http://127.0.0.1:8787/health
curl http://127.0.0.1:8787/info
```

### Android companion
```powershell
cd android
.\gradlew.bat :app:assembleDebug
```
`local.properties`: `COREPAIR_BASE_URL=http://10.0.2.2:8787/` (эмулятор).

## 12. Ограничения безопасности (MVP)

- In-memory хранение (users/sessions/pending codes/agents/rate buckets).
- Local auth: plaintext пароли в памяти, без production-grade session hardening.
- Rate limiting фиксированный оконный, in-memory (не распределенный).
- WS без auth/rate-limit (stub).
- CORS по умолчанию permissive (если allowlist не задан/невалиден).
- Нет TLS/mTLS в самом сервере (ожидается reverse proxy/infra при необходимости).
- Нет полного RBAC/tenant isolation; есть точечные owner-checks.

## 13. Что улучшать дальше (факт из текущего состояния)

1. Persistent storage + owner-binding в БД.
2. Безопасное хранение паролей/сессий в local mode (или убрать local auth из non-dev).
3. Единая authZ-модель (owner/RBAC) для HTTP/MCP/WS.
4. Rate limit на MCP/WS, audit log, structured security events.
5. Расширение MCP/WS протокола (auth/scopes/реальные события) с синхронизацией docs.
