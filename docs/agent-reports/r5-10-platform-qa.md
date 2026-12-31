# R5-10 Platform QA (cross-platform audit)

Дата: 2026-04-04  
Аудитор: субагент r5-10 (только отчёт, код не менялся)

## Область проверки

Проверены: `src/main.rs`, `src/theme.rs`, `corepair-server/src/**`, `android/**`, `.github/workflows/**`, `Cargo.toml`, `README.md`, `docs/COREPAIR.md`, `docs/TEAM_NOTES.md`.

Искал: Windows-специфику (backslash/cmd/powershell/APPDATA без fallback/`start`/CRLF/case issues), Linux-специфику (`/usr/`, `xdg-open`, `/tmp`, HOME-only assumptions), секреты в android/workflows.

## Находки

| # | Файл:строка | Проблема | Серьёзность | Рекомендация |
|---|---|---|---|---|
| 1 | `.github/workflows/release.yml:34,40,46,88,108,144` (+ `Cargo.toml:2` name=`coreide`) | Несовпадение имени бинарника: Cargo собирает `coreide`/`coreide.exe` (package name = `coreide`), а workflow ожидает `CoreIDE.exe` (Windows) и `CoreIDE` (Linux/macOS). На Linux/macOS (case-sensitive FS) шаги `Prepare artifact` не найдут файл (`test -f "$src"` / копирование) и release-сборка упадёт. На Windows обычно пройдёт из-за case-insensitive FS. | high | Привести к одному имени: либо в workflow использовать `coreide`/`coreide.exe` (и при необходимости переименовать при упаковке), либо задать `[[bin]] name = "CoreIDE"` в `Cargo.toml` и синхронизировать все места. |
| 2 | `.github/workflows/release.yml:128-132`, `.github/workflows/android.yml:31-33,43-47,60-61` | Жёстко задан путь Android SDK (`/usr/local/lib/android/sdk`, `.../cmdline-tools/latest/bin`). Это Linux-runner-специфика; в текущих job (`runs-on: ubuntu-latest`) работает, но ломко при смене образа/раннера (macOS/Windows runner или другой layout). | low | Оставить как есть для ubuntu-latest или вычислять SDK path из preinstalled env (`$ANDROID_HOME`/`$ANDROID_SDK_ROOT`) с проверкой наличия; для cmdline-tools искать доступную версию, не только `latest`. |
| 3 | `src/main.rs:4586-4606` | `open_in_os()` на Windows запускает `cmd /C start "" <path>` (`cmd` + builtin `start`). Путь передаётся аргументом процесса, но парсится командной строкой `cmd`; имена с `&`, `^`, `%`, `!` могут интерпретироваться некорректно. Также покрыты только `windows/macos/linux`; другие Unix-платформы уходят в no-op. | med | Для Windows рассмотреть `explorer.exe <path>` (для папок/файлов) или `Command::new("cmd").raw_arg(...)`/аккуратное экранирование; для неизвестных Unix можно пробовать `xdg-open` как fallback. |
| 4 | `src/main.rs:1277-1306` (и UI-команда run: `src/main.rs:1448`) | Запуск задачи выполняется без shell: команда делится по `split_whitespace()` (`cargo run`/произвольный ввод), аргументы с пробелами/кавычками не поддерживаются. На Windows shell-builtins (`dir`, `echo` как builtin-сценарии) и `.cmd`-обвязки могут вести себя не так, как ожидает пользователь; на Linux/macOS аналогично нет shell-расширений (`&&`, `|`, glob). | low | Зафиксировать как ограничение в UI/доках или добавить явный режим shell (`cmd /C` на Windows, `sh -lc` на Unix) с понятным риском; для quoted args нужен парсер аргументов. |
| 5 | `src/main.rs:811-836` | Сохранение файла пишет строку как есть через `fs::write` (LF/как в памяти). На Windows это приведёт к LF-окончаниям даже для файлов, которые были CRLF; не ломает саму IDE, но может давать неожиданные диффы/поведение в Windows-инструментах. | low | При желании сохранять оригинальный стиль переводов строк файла (detect CRLF/LF при открытии) или документировать текущее поведение. |
| 6 | `docs/TEAM_NOTES.md:677` | Док-заметка устарела: утверждает, что `settings_path()` Windows-oriented и на Linux может падать в CWD. В текущем коде (`src/main.rs:4608-4651`) есть отдельные ветки для Windows/macOS/Linux + XDG fallback. Это docs drift, не runtime-баг. | low | Обновить заметку, чтобы не вводила в заблуждение при кросс-платформенной диагностике. |

## Что проверено и не дало проблем

- **OS-cfg в коде:** `src/main.rs` корректно ограничивает Windows-only API (`#[cfg(windows)]`, `CommandExt`, `CREATE_NO_WINDOW`) в строках 21-24, 1025-1026, 1283-1286. `open_in_os` и `settings_path` разнесены по `target_os` (win/macos/linux) с fallback. `corepair-server/src/main.rs:188-205` корректно обрабатывает unix SIGTERM и `#[cfg(not(unix))]` fallback.
- **Пути/разделители:** hardcoded backslash-путей в runtime-коде Rust не найдено; используется `PathBuf::join`/`with_extension`. Поиск `\r\n` в коде: есть только осознанный trim (`src/main.rs:4300`) — нормально.
- **Linux-специфика в коде:** `/tmp`, `/usr/`, `xdg-open` как обязательный безусловный путь не используются в runtime-коде. `xdg-open` есть только в Linux-ветке `open_in_os` (ожидаемо). `HOME`/`XDG_CONFIG_HOME` используются с fallback-логикой.
- **Case sensitivity:** `corepair-server/src/routes/mobile.rs:8` включает `../../static/mobile.html`, файл реально существует как `corepair-server/static/mobile.html`. Имена `README.md`/`LICENSE` совпадают с обращениями в workflow/коде.
- **Android/секреты:** `android/local.properties` отсутствует, `android/.gitignore` игнорирует `local.properties`, `*.jks`, `*.keystore`, `.gradle/`, `build/`. В Kotlin-коде совпадения по `password/token` — это поля формы/сессии, не hardcoded secrets. Утечек ключей/токенов не найдено.
- **Workflows/секреты:** в `.github/workflows/*` используется только стандартный `secrets.GITHUB_TOKEN` (release publish). Прочих secrets/паролей/keystore/signing-ключей нет.
- **Shell в workflows:** release использует `shell: pwsh` для Windows packaging и `bash` для Linux/macOS; android/ci/pages запускаются на `ubuntu-latest` и используют bash — согласовано с runner OS.

## Итог

Критичный кросс-платформенный риск найден в release workflow (имя бинарника не совпадает с Cargo на case-sensitive ОС, п.1). Runtime-код в целом аккуратно разделён по OS (`cfg`), явных Windows-only path-хаков в corepair/android нет; секретов в android/workflows не обнаружено.