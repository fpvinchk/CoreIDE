# r5-20 — дополнительные интеграционные тесты (corepair-server)

## Контекст
- Раунд: r5 (сабагент r5-20)
- Область: `corepair-server/tests/**` (только тесты; `src/` и `Cargo.toml` не менялись)
- База до изменений: 40 тестов (4 интеграционных файла), все зелёные

## Что проверено (чтобы не дублировать)

| Запрошенный кейс | Статус до изменений | Где уже покрыто |
|---|---|---|
| 405 `method_not_allowed` + заголовок `Allow` | Частично | `api_ws_mcp_integration.rs::ws_route_rejects_post_method` проверяет только статус 405 для `POST /ws` (без проверки `Allow` и JSON shape) |
| 413 `payload_too_large` (лимит есть в коде) | Уже есть | `api_integration.rs::request_body_over_limit_is_rejected` (лимит `MAX_REQUEST_BODY_BYTES = 64*1024`, `DefaultBodyLimit`) |
| Unknown MCP method -> JSON-RPC `-32601` | Уже есть | `api_ws_mcp_integration.rs::mcp_unknown_method_returns_method_not_found` |
| `/info` содержит только безопасные поля (нет секретов/env) | Частично | `api_integration.rs::info_returns_expected_shape_and_local_auth_mode` проверяет наличие ожидаемых полей, но не отсутствие секретов/env |

## Добавлено (2 теста, без дублей)

Файл: `corepair-server/tests/api_more_integration.rs`

1. `method_not_allowed_returns_405_with_allow_header_and_shape`
   - Запрос: `POST /health` (маршрут зарегистрирован только как GET).
   - Проверяет: статус `405 Method Not Allowed`; заголовок `Allow` присутствует и содержит `GET`; тело — JSON в едином формате `{error,message}`; `error == "method_not_allowed"`.
   - Подтверждает поведение нормализации ошибок в `routes/mod.rs` (`normalize_default_error_responses` сохраняет `Allow`).

2. `info_exposes_only_safe_fields_no_secrets`
   - Запрос: `GET /info`.
   - Проверяет рекурсивно отсутствие секретоподобных ключей (`password/secret/token/api_key/apikey/jwt/supabase_url/anon_key/service_role_key/env/authorization/cookie/private_key/...` и подстроки `secret/password/token/apikey/api_key`).
   - Дополнительно sanity-check: присутствуют ожидаемые безопасные поля (`name, version, auth_mode, supabase_configured, endpoints, mcp, stats`), `name == corepair-server`, `supabase_configured == false`.

## Не добавлялось
- Отдельный новый 413-тест не добавлен: лимит есть в коде и кейс уже покрыт существующим тестом (избежание дубля).
- Отдельный новый MCP `-32601` тест не добавлен: уже покрыт существующим тестом.

## Результат тестов

Команда (из `corepair-server/`): `cargo test`

Итог: **PASS** (0 failed)

Сводка по интеграционным наборам:
- `api_integration.rs`: 12 passed
- `api_more_integration.rs`: 11 passed (включая 2 новых)
- `api_wave45_limits.rs`: 8 passed
- `api_ws_mcp_integration.rs`: 11 passed
- Unit tests: 0

Итого: **42 passed, 0 failed** (40 старых + 2 новых).

## Ограничения / примечания
- `src/` и `Cargo.toml` не изменялись.
- Git commit не выполнялся.
- Тесты следуют существующему стилю: свой `TestServer` на эфемерном порту в каждом тесте.
