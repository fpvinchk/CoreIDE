# r5-26 — Синхронизация ARCHITECTURE.md

## Что сделано
- Обновлён `docs/ARCHITECTURE.md` по фактическому состоянию репозитория (дата 2026-12-31).

## Синхронизировано с фактом
- **Desktop:** `src/main.rs` + `src/theme.rs`; стек `eframe/egui`, `syntect`, `rfd`, `serde`; описаны реальные подсистемы (файлы/табы/поиск/настройки, terminal panel через `std::process::Command`, тема Material). Явно указано отсутствие LSP/PTY/персистентности workspace.
- **corepair-server:** `axum`/`tokio`, `tower-http`, tracing; in-memory `AppState` (users/sessions/pairings/agents/rate-limit), TTL/лимиты из кода. Auth: local in-memory или Supabase GoTrue proxy. Маршруты: health/version/info, auth, pairing, agents, mobile (`/`, `/mobile`), MCP (`/mcp`, JSON-RPC methods/tools), WS (`/ws`, stub). Ограничения (no DB, no production hardening) зафиксированы.
- **Android:** Kotlin + Jetpack Compose (Material 3), MVVM-структура (`CorePairApi`, `SessionStore`, `AppViewModel`, `Screens`/`Theme`), фактические возможности/ограничения.
- **Docs/site (GitHub Pages):** `docs/` как источник, деплой через `.github/workflows/pages.yml`.
- **CI/Release/Packaging:** отражены `ci.yml`, `release.yml`, `android.yml`, `pages.yml`; Linux packaging (`packaging/linux/coreide.desktop`, `install.sh`).

## Добавлено
- Раздел **«Кросс-платформенность»**: пути `settings.json` по ОС (Windows/macOS/Linux + fallback) и поведение `open_in_os()` (explorer/open/xdg-open).

## Ограничения/примечания
- Изменён только `docs/ARCHITECTURE.md` (+ этот отчёт).
- Несуществующие возможности (LSP/PTY/персистентность сервера/сквозная интеграция desktop<->server) не заявлены как реализованные.
