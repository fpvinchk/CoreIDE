# CoreIDE — Архитектура

> **Статус:** рабочий архитектурный снимок по фактическому состоянию репозитория.
> **Актуально на:** 2026-12-31
> **Охват:** desktop (`src/`), `corepair-server` (Rust/Axum), Android companion (Kotlin/Compose), сайт `docs/` (GitHub Pages), CI/packaging.

Документ фиксирует реальную структуру системы и границы ответственности. Планируемое помечено отдельно и не подаётся как реализованное.

---

## 1. Цели и non-goals

### Цели

- **Local-first desktop-редактор:** открытие/редактирование/сохранение файлов и базовая работа с папкой проекта без обязательного backend.
- **Нативный desktop на Rust:** `eframe/egui` UI, подсветка синтаксиса через `syntect`, нативные диалоги файлов через `rfd`.
- **CorePair как опциональный слой:** отдельный сервер для auth/pairing/agent registry и MCP-инструментов; desktop может работать без него.
- **Компаньоны:** Android-приложение (pairing/auth/список агентов) и мобильная web-страница `/mobile` от corepair-server.
- **Прозрачные контракты:** HTTP JSON, MCP JSON-RPC (`/mcp`), WS stub (`/ws`) — только то, что реально реализовано.

### Non-goals (текущее состояние)

- **Не IDE-платформа "всё-в-одном":** нет LSP, встроенного терминала/PTY, debugger, Git UI, plugin marketplace.
- **Не production-ready backend:** хранение в памяти (in-memory), нет постоянной БД/миграций, ограниченная security-модель.
- **Не сквозная E2E-интеграция desktop <-> server:** desktop не имеет встроенного auth/pairing/MCP-клиента к corepair-server.
- **Не обещается персистентность серверных данных:** пользователи/сессии/pairing/device codes/agents теряются при перезапуске corepair-server.

---

## 2. Карта репозитория

| Область | Путь | Технологии | Назначение |
|---|---|---|---|
| Desktop | `src/main.rs`, `src/theme.rs`, `Cargo.toml` | Rust 2021, `eframe/egui`, `syntect`, `rfd`, `serde` | Локальный GUI-редактор |
| CorePair server | `corepair-server/` | Rust 2021, `axum`, `tokio`, `tower-http`, `serde_json` | Auth/pairing/agents/MCP/WS API |
| Android companion | `android/` | Kotlin, Jetpack Compose, Material 3, Gradle | Мобильный компаньон для CorePair |
| Сайт/доки | `docs/` (`index.html`, `*.md`, `.nojekyll`) | Static HTML/Markdown | GitHub Pages сайт и документация |
| CI | `.github/workflows/ci.yml`, `release.yml`, `android.yml`, `pages.yml` | GitHub Actions | Проверки, релизы, APK, Pages |
| Packaging (Linux) | `packaging/linux/` | `.desktop`, shell script | Локальная установка desktop-артефакта |

---

## 3. Высокоуровневая схема

```text
┌──────────────────────────────┐
│      CoreIDE Desktop         │
│  src/main.rs + src/theme.rs  │
│  eframe/egui + syntect + rfd │
│  local files / settings JSON │
└──────────────┬───────────────┘
               │ (опционально, отдельный процесс; прямой интеграции в UI нет)
               ▼
┌──────────────────────────────────────────────────────────┐
│                   corepair-server (axum/tokio)           │
│  routes: health/auth/pairing/mobile/mcp/ws              │
│  state: in-memory (users/sessions/pairings/agents/rl)   │
│  auth: local in-memory OR Supabase GoTrue proxy         │
└──────────────┬───────────────────────────────┬──────────┘
               │ HTTP JSON                     │ WS / HTTP
               ▼                               ▼
┌──────────────────────────┐        ┌──────────────────────┐
│   Android companion      │        │  Mobile web (/mobile)│
│ Kotlin/Compose, MVVM     │        │  static HTML from    │
│ DataStore + CorePairApi  │        │  corepair-server     │
└──────────────────────────┘        └──────────────────────┘

┌──────────────────────────┐        ┌──────────────────────┐
│ docs/ (GitHub Pages)     │        │ GitHub Actions CI    │
│ static site + markdown   │        │ build/test/release   │
└──────────────────────────┘        └──────────────────────┘
```

---

## 4. Desktop (CoreIDE)

**Исходники:** `src/main.rs` (основная логика UI/редактора), `src/theme.rs` (Material-подобная тема), `Cargo.toml`.

### Стек и факты
- `eframe = 0.31` / `egui = 0.31` — окно, рендер, input.
- `syntect 5` — подсветка синтаксиса (грамматики/темы syntect).
- `rfd 0.15` — нативные диалоги открытия/сохранения/выбора папки.
- `serde`/`serde_json` — сериализация настроек.
- Без LSP, без встроенного терминала/PTY, без persistent project-index/БД.

### Основные подсистемы (по коду)
- **App state:** монолитная структура `CoreIdeApp` (файлы/табы, дерево проекта, поиск, настройки, UI-состояние).
- **Файлы/проект:** open folder/open file/save/save as, дерево директорий, вкладки, dirty-state, auto-save по таймеру (настройка), watcher-подобные проверки изменений.
- **Редактор:** текстовый буфер, подсветка syntect, поиск/замена, goto line, комментарии, автоскобки, форматирование (простое), minimap/outline (по возможности текущей реализации).
- **Terminal panel:** панель вывода/команд через процессы ОС (`std::process::Command`), не PTY.
- **Theme/UI:** `theme.rs` содержит `MaterialTheme`/палитру; поддержка светлой/тёмной/акцентных параметров.
- **Настройки:** JSON-файл на диске (путь зависит от ОС, см. раздел «Кросс-платформенность»); загрузка при старте, сохранение из UI.

### Явные ограничения desktop
- Нет сетевой синхронизации и аккаунтов.
- Нет LSP/semantic completion/diagnostics из language server.
- Нет настоящего PTY/интерактивного терминала.
- Нет гарантированной персистентности сессии рабочего пространства кроме настроек.

---

## 5. corepair-server

**Исходники:** `corepair-server/src/{main.rs,routes/,state.rs,models.rs,error.rs,supabase.rs}`.

### Стек и рантайм
- `axum 0.8` + `tokio` (multi-thread runtime), `tower-http` (trace, CORS).
- `tracing`/`tracing_subscriber` для логов (`RUST_LOG`).
- Конфиг через env: `COREPAIR_PORT` (default `8787`), `COREPAIR_BIND` (default `127.0.0.1`), `COREPAIR_CORS_ORIGINS`, Supabase env.
- CORS: permissive по умолчанию; allowlist через `COREPAIR_CORS_ORIGINS` (поддержка `*`).
- Ограничение тела запроса: 64 KiB (через middleware/limit).

### Состояние (in-memory)
`AppState` (`state.rs`) хранит в `RwLock<InnerState>`:
- users/sessions (local auth) или Supabase-конфигурация;
- pending device codes (pairing) с TTL/интервалом polling;
- зарегистрированные агенты + heartbeat/online window;
- rate-limit ключи (in-memory).

Лимиты/TTL заданы константами (например `DEVICE_CODE_TTL_MINUTES=10`, `DEVICE_CODE_INTERVAL_SECONDS=5`, `ONLINE_WINDOW_SECONDS=90`, лимиты на users/sessions/pending/agents/rate-limit keys). При рестарте данные теряются.

### Auth
- `GET /api/v1/auth/config` — режим auth.
- Local mode (без Supabase): register/login/me/logout/refresh в памяти; пароль хранится в in-memory модели (MVP).
- Supabase mode (если заданы `SUPABASE_URL` + `SUPABASE_ANON_KEY`): proxy к GoTrue (`supabase.rs`) для register/login/me/logout/refresh.
- Bearer token используется для защищённых операций (например часть pairing/agents/MCP tools).

### Маршруты (фактические)
- Health/info: `GET /health`, `GET /version`, `GET /info`.
- Mobile UI: `GET /`, `GET /mobile` (статический `static/mobile.html`, no-store).
- Auth: `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/auth/me`, `POST /api/v1/auth/logout`, `POST /api/v1/auth/refresh`, `GET /api/v1/auth/config`.
- Pairing: `POST /api/v1/pair/device-code`, `POST /api/v1/pair/confirm`, `POST /api/v1/pair/poll`.
- Agents: `GET /api/v1/agents`, `GET /api/v1/agents/{id}`, `DELETE /api/v1/agents/{id}`, `POST /api/v1/agents/heartbeat`.
- MCP: `POST /mcp` (JSON-RPC), `GET/POST /mcp/*` -> 405 JSON.
- WS: `GET /ws` (upgrade).

### MCP
Реализованные методы: `initialize`, `ping`, `tools/list`, `tools/call`, `notifications/initialized`.
Инструменты: `ping`, `get_server_info`, `server_status`, `list_agents`, `get_agent`, `create_pair_code`, `get_pair_status`, `revoke_agent`.
Часть инструментов требует Bearer token.

### WebSocket
`/ws` — stub для проверки канала/протокола: поддерживает `hello`, `ping`, `close`; лимиты на размер сообщения, число сообщений и idle-timeout. Это не production event-bus и не поток задач.

### Наблюдаемость и тесты
- `/health` и `/info` отдают версию, uptime, auth mode, stats.
- Graceful shutdown по Ctrl+C / SIGTERM.
- В `corepair-server/tests/http_api.rs` есть тесты HTTP/MCP/WS/pairing/auth сценариев.

---

## 6. Android companion

**Исходники:** `android/app/src/main/java/com/coreide/corepair/`.

### Стек
- Kotlin + Jetpack Compose + Material 3.
- `minSdk 26`, `target/compileSdk 34`.
- Сетевой стек: OkHttp/Retrofit/Moshi (по зависимостям проекта), состояние UI — Compose + ViewModel.

### Структура (MVVM)
- `data/Models.kt` — DTO/модели.
- `data/CorePairApi.kt` — HTTP API клиент CorePair.
- `data/SessionStore.kt` — локальное хранение сессии/настроек (DataStore).
- `ui/AppViewModel.kt` — состояние экрана, вызовы API, orchestration.
- `ui/CorePairApp.kt`, `ui/Screens.kt`, `ui/Theme.kt` — Compose UI.
- `MainActivity.kt` — entry point.

### Фактические возможности
- Проверка сервера (`/health`, `/api/v1/auth/config`).
- Register/login/logout/me через API сервера.
- Создание/polling pairing code, отображение статуса/агентов.
- URL сервера задаётся в UI; для эмулятора типично `http://10.0.2.2:8787`.

### Ограничения
- Companion MVP, не hardened production-клиент.
- Нет полноценного refresh lifecycle/secure storage hardening/deep links/push.
- Поведение зависит от текущего контракта corepair-server (in-memory, owner-token правила).

---

## 7. Сайт документации (GitHub Pages)

- Источник: каталог `docs/` (`index.html`, markdown-документы, ассеты).
- Деплой: `.github/workflows/pages.yml` публикует `docs/` в GitHub Pages при push в `main` / вручную.
- Перед деплоем workflow проверяет наличие и непустоту `docs/index.html`.
- Назначение: публичная страница/документация проекта, не runtime-компонент CoreIDE.

---

## 8. CI / Release / Packaging

### CI (`.github/workflows/ci.yml`)
- **Desktop:** `cargo check`, `cargo test --verbose`, `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings` (Linux + Windows + macOS).
- **CorePair server:** `cargo check/test/fmt/clippy` в `corepair-server/`.
- **Android:** lint/test/assembleDebug (best-effort на `continue-on-error` в рамках job).
- **Docs checks:** проверка структуры `docs/`, smoke-проверка ссылок в HTML/MD, markdown sanity.

### Release (`.github/workflows/release.yml`)
- Триггер: tag `v*` или manual dispatch.
- Собирает desktop-артефакты для Windows/Linux/macOS, формирует checksums.
- Параллельно best-effort собирает Android debug APK.
- Публикует GitHub Release с артефактами и ссылкой на `docs/CHANGELOG.md`.

### Android workflow (`.github/workflows/android.yml`)
- Отдельная сборка debug APK (push/PR по `android/**` или manual), артефакт + sha256.

### Pages (`.github/workflows/pages.yml`)
- Деплой `docs/` в GitHub Pages.

### Packaging Linux (`packaging/linux/`)
- `coreide.desktop` — desktop entry (Exec=`coreide`, категории Development/IDE).
- `install.sh` / `README.md` — локальная установка собранного бинарника/иконки/desktop entry.

---

## 9. Кросс-платформенность

### Desktop: поддерживаемые ОС
- Windows, macOS, Linux (сборка/CI и release workflow покрывают три ОС).

### Пути настроек (фактическая логика `settings_path()` в `src/main.rs`)
Настройки сохраняются в `settings.json`.

| ОС | Основной путь | Fallback |
|---|---|---|
| Windows | `%APPDATA%\CoreIDE\settings.json` | `%USERPROFILE%\.coreide\settings.json` (или `%HOME%`) |
| macOS | `~/Library/Application Support/CoreIDE/settings.json` | `~/.coreide/settings.json` |
| Linux | `$XDG_CONFIG_HOME/CoreIDE/settings.json` (если задан и не пуст) иначе `~/.config/CoreIDE/settings.json` | `~/.coreide/settings.json` |

Общий fallback: `~/.coreide/settings.json`, затем `.coreide/settings.json` (относительный).

### Открытие в ОС (`open_in_os()`)
- Windows: `explorer <path>`
- macOS: `open <path>`
- Linux: `xdg-open <path>`
- Прочие ОС: no-op.

### Прочие платформенные различия
- Пути/окружение терминальных команд зависят от ОС/шелла пользователя (desktop запускает команды через `Command`).
- Android companion — отдельный клиент (не desktop runtime).
- CorePair server по умолчанию биндинг `127.0.0.1:8787`; для доступа с устройства/эмулятора требуется доступный host/port.

---

## 10. Наблюдаемость и эксплуатация

- **Desktop:** статус/ошибки в UI; логи — стандартный вывод процесса.
- **Server:** `tracing` + `tower-http` trace layer, `/health`/`/info` (uptime, auth mode, stats), graceful shutdown.
- **CI:** автоматические проверки Rust/Android/docs и сборка release-артефактов.

---

## 11. Ближайшие архитектурные шаги (не реализовано)

1. Разделить монолит `src/main.rs` на модули (editor/workspace/settings/commands/ui).
2. Добавить персистентность corepair-server (SQLite/Postgres) вместо in-memory.
3. Довести owner-bound модель и security hardening (хранение паролей/секретов, rate-limit, audit, CORS/TLS профиль).
4. Реальный realtime/event-bus для WS и/или интеграцию desktop <-> server (явный контракт).
5. Улучшить тестовое покрытие desktop/UI и интеграционные E2E сценарии.

Этот список — направление работ, а не описание текущих возможностей.
