# Отчёт r4-87 — финальная синхронизация PRODUCT_SPEC

**Дата:** 2026-12-25  
**Агент:** r4-87 (subagent)  
**Файл в работе:** `docs/PRODUCT_SPEC.md` (только этот файл изменён в рамках задачи)  
**Отчёт:** `docs/agent-reports/r4-87-spec-final.md`

## Задача

Синхронизировать `docs/PRODUCT_SPEC.md` с фактическим состоянием после волн 4–8: отметить реализованное (поиск по проекту, запуск сборки/запуска, git-ветка в статус-баре, SVG/скриншоты, WS hello/ping, rate-limit, PWA meta, 40 серверных тестов + 11 theme tests). Не обещать того, чего нет (LSP, PTY, persistence).

## Что проверено по коду (факты)

### Desktop (`src/main.rs`, `src/theme.rs`)
- **Поиск по текущему файлу** есть: `find_open/find_query/find_matches` и команда/подсказка `Ctrl+F` (`src/main.rs`, строки около 379–384, 497–506, 534–549).
- **Поиск по проекту** есть: `ProjectSearchState`, команды/триггеры `search project` / `project search` / `grep` / `global search`, функции `open_project_search()` и `start_project_search()` (`src/main.rs`, около 287–320, 506, 1475, 2803–2809).
- **Запуск сборки/запуска** есть: команды palette `build` (`cargo build в папке проекта`) и `run` (`cargo run в папке проекта`), task runner (`RunTask`, `start_run_task`, вывод в `run_task.output`) (`src/main.rs`, около 287–320, 389–397, 505, 553, 1152–1158, 1221+).
- **Git-ветка в статус-баре** есть: поля `git_branch/git_branch_rx/git_branch_last_poll/git_branch_pending`, планирование обновления `schedule_git_branch_refresh()` (`src/main.rs`, около 507–511, 555–561, 665–680, 1002+).
- **Theme tests:** в `src/theme.rs` найдено 11 тестов (`rg "#\[test\]" src/theme.rs` → 11).

### CorePair server (`corepair-server/`)
- **WS hello/ping/hello_ack** реализованы: при подключении отправляется `hello`; входящие JSON-сообщения поддерживают `hello` → `hello_ack`, `ping` → `pong`, `close` → `bye`; есть ограничения размера/idle/message count и обработка ошибок (`corepair-server/src/routes/ws.rs`, строки 26–43, 72–91, 172–305).
- **Rate limit** реализован (базовый, in-memory, fixed window): `RateBucket`, `rate_limit_or_error()`, `cleanup_rate_limits()`, константы/проверки в `corepair-server/src/state.rs` (строки около 23, 76, 126–159, 275–305, 353–356, 435–441, 561, 684–708).
- **Серверные тесты:** 40 тестов в `corepair-server/tests/` (`api_integration.rs`, `api_more_integration.rs`, `api_wave45_limits.rs`, `api_ws_mcp_integration.rs`); подсчёт `rg "#\[tokio::test\]|#\[test\]" corepair-server/tests` → 40.

### Mobile/docs артефакты
- **PWA/meta** в `corepair-server/static/mobile.html`: `viewport`, `theme-color` (meta + JS-обновление), `manifest` (data URL) (`mobile.html`, строки 5, 8, 15, 26–30, 878).
- **SVG/скриншоты**: `docs/icon.svg` существует; каталог `docs/screenshots/` существует.

## Изменения в `docs/PRODUCT_SPEC.md`

1. **Раздел 2 (Текущее состояние репозитория):** обновлены факты по desktop/CorePair/mobile/docs.
   - Desktop: добавлены поиск по проекту, build/run задачи, git-ветка в статус-баре.
   - CorePair: добавлены WS hello/ping/hello_ack + лимиты, базовый rate-limit, упоминание 40 интеграционных тестов.
   - Mobile web: добавлены базовые PWA/meta (viewport, theme-color, manifest/data icon).
   - Docs: добавлены `docs/icon.svg` и `docs/screenshots/`.

2. **Раздел 5 (Ограничения и допущения):** уточнены границы без завышения обещаний.
   - Заменено «Терминал/задачи в desktop не встроены» на точную формулировку: есть build/run задачи с выводом, но **нет интерактивного PTY/встроенной shell-сессии**.
   - «Поиск по проекту не реализован» заменён на «реализован базово» (без семантического/индексного IDE-поиска).
   - Явно сохранено: **нет LSP/IDE-интеллектуальности** (включая LSP).
   - Явно сохранено: **нет персистентной БД/хранилища** для CorePair (in-memory), rate-limit только базовый.

3. **Раздел 7.1 (сценарий desktop):** добавлены поиск по проекту и запуск build/run как фактические возможности.

4. **Раздел 8 (Функциональные требования):** синхронизированы списки desktop/CorePair/mobile (project search, build/run, git branch, WS hello/ping, rate limit, PWA/meta).

5. **Раздел 12 (Метрики/качество):** добавлено factual-упоминание автоматических проверок (40 server integration tests + 11 theme unit tests).

## Что намеренно НЕ заявлено как реализованное

- **LSP / IDE-интеллект** (autocomplete/diagnostics/go-to-definition/refactor) — не заявлено.
- **Интерактивный PTY/встроенный терминал** — не заявлено (только задачи build/run с выводом).
- **Persistence/БД для CorePair** — не заявлено (состояние in-memory).
- **Production-hardening** (полноценный RBAC/аудит/TLS/угрозмодель/production rate limiting) — не заявлено.

## Ограничения / примечания

- Проверка выполнялась статическим осмотром кода/файлов и подсчётом тестов через `rg`; тесты не запускались в этом проходе.
- `cargo check`/smoke не запускались (задача была на синхронизацию спецификации по известным фактам и подтверждение по коду).
- Изменения ограничены файлом `docs/PRODUCT_SPEC.md`; отчёт создан в `docs/agent-reports/r4-87-spec-final.md`.

## Статус

✅ Спецификация синхронизирована с указанными фактами волн 4–8 без обещаний LSP/PTY/persistence.