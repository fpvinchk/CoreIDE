# r5-21 — About / платформа (Round 5)

## Что сделано
- `src/main.rs`: `min_inner_size` окна поднят до `[1024.0, 640.0]` (было `980x640`, требование — разумный минимум).
- `src/main.rs` (настройки, блок «О программе»): добавлен раздел с версией (`env!("CARGO_PKG_VERSION")`), ОС (`std::env::consts::OS`), платформой сборки и путём к файлу настроек (`settings_path().display()`).
- `src/main.rs` (статус-бар): вместо хардкода `CoreIDE 0.1.0` выводится `CoreIDE {CARGO_PKG_VERSION} · {platform_label()}`.
- `src/main.rs`: добавлен хелпер `platform_label()` → `"{OS}-{ARCH}"` (напр. `windows-x86_64` / `linux-x86_64`) через `std::env::consts::{OS, ARCH}`.

## Файлы
- `src/main.rs` (единственный изменённый файл кода)
- `docs/agent-reports/r5-21-about-platform.md` (этот отчёт)

## Проверки
- `cargo fmt --check` — OK
- `cargo check` — OK (`Finished dev profile`)
- `cargo test` — OK (12 passed, 0 failed)

## Ограничения / примечания
- Строка платформы формируется на этапе компиляции/рантайма из `std::env::consts` (target OS/ARCH), без внешних зависимостей.
- Коммиты не создавались (по правилу задачи).
- Крупных рефакторингов не делалось.
