# r5-30 QA wave 3 (packaging/docs/secrets)

Ограничение: код не менялся, git commit не делался. Проверка только чтением/локальными валидаторами.

## 1) Валидность packaging / server / docker

- `packaging/server/*`: существует
- `corepair-server/Dockerfile`: существует
- `packaging/linux/*`: ['README.md', 'coreide.desktop', 'install.sh', 'uninstall.sh']

### packaging/linux/coreide.desktop
- Формат: INI-подобный `.desktop` (XML/YAML парсер не применим) — структура ключ=значение корректна.
- UTF-8 strict decode: OK.
- U+FFFD (символ замены): не найден.
- Литерал `??????` в Comment: ДА (сломанная/неперекодированная строка).
- `Type=Application`
- `Name=CoreIDE`
- `Comment=?????? ????? ??????????`
- `Exec=coreide`
- `Icon=coreide`
- `Terminal=false`
- `Categories=Development;IDE;`
- Замечание: `Comment` содержит мусорные `?` вместо русского текста; для пользовательского пакета это битая локализация.

### packaging/linux/install.sh
- `bash -n packaging/linux/install.sh`: **exit 0** (синтаксис OK; stderr от WSL systemd-шум окружения, не ошибка скрипта).
- Shebang: `#!/usr/bin/env bash`; `set -euo pipefail`: да.
- Копирует бинарь в `~/.local/bin/coreide`, desktop в `~/.local/share/applications/`, icon в `~/.local/share/icons/hicolor/scalable/apps/coreide.svg`.
- Проверяет наличие исходного бинаря и печатает usage при отсутствии — OK.
- Не проверяет наличие `coreide.desktop`/`assets/icon.svg` (при запуске не из ожидаемого расположения упадёт по `set -e`, но сообщение будет неявным).

### packaging/linux/README.md
- Markdown, читается. Содержит команды установки зависимостей и запуска install.sh.
## 2) Release workflow vs Cargo / сценарий чистой Ubuntu

### Имена пакетов (Cargo)
- `Cargo.toml` (root): name=`coreide`, version=`0.1.0`
- `corepair-server/Cargo.toml`: name=`corepair-server`, version=`0.1.0`

### Матрица release.yml (извлечённые поля)
- os=windows runner=windows-latest target=x86_64-pc-windows-msvc binary=`coreide.exe` artifact=`CoreIDE-windows-x64`
- os=linux runner=ubuntu-latest target=x86_64-unknown-linux-gnu binary=`coreide` artifact=`CoreIDE-linux-x64`
- os=macos runner=macos-14 target=aarch64-apple-darwin binary=`coreide` artifact=`CoreIDE-macos-arm64`

### Сверка имён
- windows: binary `coreide.exe` vs Cargo `coreide` -> OK
- linux: binary `coreide` vs Cargo `coreide` -> OK
- macos: binary `coreide` vs Cargo `coreide` -> OK

### Упоминание corepair-server в release.yml
- **Нет упоминаний** `corepair`/`docker` в `.github/workflows/release.yml`.
- Следствие: release workflow собирает только desktop `coreide`; отдельный бинарь/образ corepair-server в релиз не публикуется.

### Упоминание packaging/ в release.yml
- L116: `if [ -f "packaging/linux/coreide.desktop" ]; then`
- L117: `cp "packaging/linux/coreide.desktop" "$pkg/coreide.desktop"`

### Мысленный сценарий: чистый Ubuntu (desktop x64)
1. **Скачивание релиза**: asset `CoreIDE-linux-x64.tar.gz` (по матрице artifact). Имя файла/архива в workflow нужно сверить с реальной командой упаковки; риск: если имя архива отличается, инструкция пользователя расходится.
2. **Зависимости рантайма**: README (`packaging/linux/README.md`) перечисляет `libgtk-3-dev libxcb-render0-dev libxcb-shape0-dev libxcb-xfixes0-dev libxkbcommon-dev libssl-dev pkg-config`. Для *запуска* собранного бинаря dev-пакеты обычно не нужны, но нужны runtime-библиотеки (`libgtk-3-0`, `libxcb-*`, `libxkbcommon0`, `libssl3` и т.д.). Док смешивает "сборка/рантайм" и может ввести в заблуждение.
3. **Распаковка**: пользователь получает `coreide` (имя совпадает с Cargo). OK.
4. **`bash packaging/linux/install.sh [path]`**: ожидает бинарь по пути или `target/release/coreide`. На чистой машине без сборки пользователь должен передать путь к распакованному бинарю — это описано, но неочевидно. Если запустить из произвольной папки без аргумента, скрипт упадёт с "Binary not found".
5. **Icon/desktop**: install.sh берёт `assets/icon.svg` и `packaging/linux/coreide.desktop` относительно своего расположения. Это работает только если запускать скрипт из распакованного репо/пакета с сохранённой структурой. В релизном tar.gz (если там только бинарь) **установить через install.sh нельзя** — сломается на отсутствующих icon/desktop.
6. **Desktop Entry Comment**: содержит `??????` — косметический дефект, но виден в меню.
7. **PATH**: скрипт кладёт в `~/.local/bin`, но не проверяет/не добавляет PATH. На чистом Ubuntu может потребоваться relogin.
8. **corepair-server**: Dockerfile отсутствует, packaging/server отсутствует, release.yml не собирает сервер. Для "server mode" из docs/PLATFORMS (`cargo run -p corepair-server -- --listen ...`) на чистой машине нужен исходник + Rust toolchain; готового server-артефакта в релизе нет.
## 3) Противоречия README / USER_GUIDE / PLATFORMS / docs

### 3.1 Пути настроек
- `docs/USER_GUIDE.md:100`: Файл `settings.json` (путь определяется в `settings_path()` в `src/main.rs`):
- `docs/USER_GUIDE.md:102`: - Windows: `%APPDATA%\CoreIDE\settings.json` (если задан `APPDATA`); запасной вариант — `%USERPROFILE%\.coreide\settings.json` (или `%HOME%\.coreide\settings.json`).
- `docs/USER_GUIDE.md:103`: - Linux: `$XDG_CONFIG_HOME/CoreIDE/settings.json` (если переменная задана и не пуста), иначе `~/.config/CoreIDE/settings.json`.
- `docs/USER_GUIDE.md:104`: - macOS: `~/Library/Application Support/CoreIDE/settings.json`.
- `docs/USER_GUIDE.md:105`: - Fallback (если ОС не определена веткой выше): `~/.coreide/settings.json`.
- `docs/PLATFORMS.md:9`: | Windows 10/11 x86_64 (desktop) | CI: `check`/`test` на `windows-latest` (`.github/workflows/ci.yml`). Релиз: сборка на `windows-latest`, target `x86_64-pc-windows-msvc` (`.github/workflows/release.yml`). | `CoreIDE-windows-x64.zip` (+ `.sha256`, checksums). | Сборка `cargo build --release --locked`. Упаковка: `coreide.exe`, `LICENSE`, `README.md` (PowerShell `Compress-Archive`). Путь настроек: `%APPDATA%\CoreIDE\settings.json` (fallback: `%USERPROFILE%\.coreide\settings.json`, затем `~/.coreide/settings.json`). Открытие папки/пути в ОС: `cmd /C start "" <path>` (`src/main.rs`, `open_in_os` / `settings_path`). | Автоматической проверки на чистой Windows 10/11 вне CI нет; фактическая работоспособность зависит от окружения пользователя. Подпись/installer не оформлены в workflow. |
- `docs/PLATFORMS.md:10`: | Linux x86_64 (desktop) | CI: `fmt`/`clippy`/`test`/`check` на `ubuntu-latest` (`.github/workflows/ci.yml`). Релиз: сборка на `ubuntu-latest`, target `x86_64-unknown-linux-gnu` (`.github/workflows/release.yml`). | `CoreIDE-linux-x64.tar.gz` (+ `.sha256`, checksums). | Системные зависимости для сборки: `pkg-config`, `libgtk-3-dev`, `libxcb-render0-dev`, `libxcb-shape0-dev`, `libxcb-xfixes0-dev`, `libxkbcommon-dev`, `libssl-dev` (CI/release, `apt-get`). Упаковка: `coreide` (chmod +x), `LICENSE`, `README.md`, `coreide.desktop` (берётся из `packaging/linux/coreide.desktop`, иначе генерируется минимальный), `assets/icon.svg` при наличии. Локальная установка: `packaging/linux/install.sh` (копирует в `~/.local/bin`, `~/.local/share/applications`, `~/.local/share/icons/hicolor/scalable/apps`, при наличии обновляет desktop database). Путь настроек: `$XDG_CONFIG_HOME/CoreIDE/settings.json` или `~/.config/CoreIDE/settings.json` (fallback `~/.coreide/settings.json`). Открытие папки/пути: `xdg-open <path>`. | Проверка в CI — Ubuntu; совместимость с другими дистрибутивами/DE не подтверждена отдельной матрицей. Нужны runtime-зависимости GTK3/X11/Wayland-окружения (на целевой системе). Пакеты deb/rpm/AppImage не собираются. |
- `docs/PLATFORMS.md:11`: | macOS arm64 (desktop) | CI: отдельной macOS-сборки/тестов нет (CI только Ubuntu/Windows). Релиз: сборка на `macos-14`, target `aarch64-apple-darwin` (`.github/workflows/release.yml`). | `CoreIDE-macos-arm64.tar.gz` (+ `.sha256`, checksums). | Упаковка: `coreide` (chmod +x), `LICENSE`, `README.md`; sha256 через `sha256sum` или `shasum -a 256`. Путь настроек: `~/Library/Application Support/CoreIDE/settings.json` (fallback `~/.coreide/settings.json`). Открытие папки/пути: `open <path>` (`src/main.rs`). | Сборка проверяется только в GitHub Actions (`macos-14`), на реальном Mac не подтверждалась. Нет universal/x86_64 macOS артефакта, notarization/signing не настроены; возможны ограничения Gatekeeper при ручной установке. |

### 3.2 Порты / server mode
- `README.md:66`: 3. Для CorePair server (systemd): см. [`packaging/server/`](packaging/server/README.md) (юнит [`corepair-server.service`](packaging/server/corepair-server.service)).
- `README.md:124`: ├── corepair-server/     # CorePair backend (Rust, axum): auth, pairing, MCP, /mobile
- `README.md:148`: cd corepair-server
- `README.md:157`: curl http://127.0.0.1:8787/health
- `README.md:158`: curl http://127.0.0.1:8787/info
- `README.md:163`: - Health: `http://127.0.0.1:8787/health`
- `README.md:164`: - Info: `http://127.0.0.1:8787/info`
- `README.md:165`: - Mobile web: `http://127.0.0.1:8787/mobile`
- `README.md:166`: - MCP: `http://127.0.0.1:8787/mcp`
- `README.md:167`: - WebSocket: `ws://127.0.0.1:8787/ws`
- `README.md:176`: - создавать pairing code и проверять статус привязки;
- `README.md:181`: Подробно: [android/README.md](android/README.md) и [corepair-server/README.md](corepair-server/README.md)
- `README.md:192`: - [corepair-server/README.md](corepair-server/README.md#ограничения-текущие) — текущие ограничения CorePair
- `docs/USER_GUIDE.md:131`: cd corepair-server
- `docs/USER_GUIDE.md:138`: - `http://127.0.0.1:8787/health`
- `docs/USER_GUIDE.md:139`: - `http://127.0.0.1:8787/info`
- `docs/USER_GUIDE.md:140`: - `http://127.0.0.1:8787/mobile`
- `docs/USER_GUIDE.md:141`: - `http://127.0.0.1:8787/mcp`
- `docs/USER_GUIDE.md:142`: - `ws://127.0.0.1:8787/ws`
- `docs/USER_GUIDE.md:146`: Подробности: `docs/COREPAIR.md` и `corepair-server/README.md`.
- `corepair-server/README.md:3`: `corepair-server` — MVP-бэкенд CorePair (pairing устройств/агентов для CoreIDE) на Rust (`axum` + `tokio`).
- `corepair-server/README.md:13`: Хранилище сейчас in-memory: пользователи, сессии, pairing codes и агенты теряются при перезапуске.
- `corepair-server/README.md:20`: cd corepair-server
- `corepair-server/README.md:29`: curl http://127.0.0.1:8787/health
- `corepair-server/README.md:30`: curl http://127.0.0.1:8787/info
- `corepair-server/README.md:34`: - локально: `http://127.0.0.1:8787/mobile`
- `corepair-server/README.md:35`: - с телефона в той же LAN: `http://<PC_IP>:8787/mobile`
- `corepair-server/README.md:165`: curl -X POST http://127.0.0.1:8787/mcp \
- `corepair-server/README.md:171`: curl -X POST http://127.0.0.1:8787/mcp \

### 3.3 Имена команд/бинарей
- `README.md:3`: <img src="assets/icon.svg" width="120" alt="CoreIDE logo" />
- `README.md:5`: # CoreIDE
- `README.md:9`: [![CI](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/ci.yml/badge.svg)](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/ci.yml)
- `README.md:10`: [![Release](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/release.yml/badge.svg)](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/release.yml)
- `README.md:11`: [![Android APK](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/android.yml/badge.svg)](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/android.yml)
- `README.md:12`: [![Pages](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/pages.yml/badge.svg)](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/pages.yml)
- `README.md:24`: **CoreIDE** — local-first desktop-среда для работы с кодом и проектами на Rust. Основная идея: быстрый нативный desktop на `eframe/egui` и отдельный backend-слой **CorePair** для pairing, агентов и мобильного companion-приложения.
- `README.md:35`: ![Превью интерфейса CoreIDE — редактор кода, дерево проекта и встроенный терминал](docs/screenshots/coreide-preview.svg)
- `README.md:47`: Готовые сборки на [Releases](https://github.com/nikitawcnu-bit/CoreIDE/releases). Для Android debug APK: [Android workflow](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/android.yml).
- `README.md:60`: 1. Скачайте `.zip` из Releases, распакуйте, запустите `coreide.exe`.
- `README.md:65`: 2. При необходимости запустите [`install.sh`](packaging/linux/install.sh) из `packaging/linux` (удаление — [`uninstall.sh`](packaging/linux/uninstall.sh)).
- `README.md:66`: 3. Для CorePair server (systemd): см. [`packaging/server/`](packaging/server/README.md) (юнит [`corepair-server.service`](packaging/server/corepair-server.service)).
- `README.md:71`: 1. Скачайте `.tar.gz` (arm64) из Releases, распакуйте, запустите `coreide`.
- `README.md:76`: - APK: [Actions / Android workflow](https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/android.yml).
- `README.md:83`: git clone https://github.com/nikitawcnu-bit/CoreIDE.git
- `README.md:84`: cd CoreIDE
- `README.md:94`: Бинарник: `target/release/` (`coreide` / `coreide.exe`).
- `README.md:119`: CoreIDE/
- `README.md:120`: ├── src/                 # Desktop-приложение CoreIDE (Rust, eframe/egui)
- `README.md:124`: ├── corepair-server/     # CorePair backend (Rust, axum): auth, pairing, MCP, /mobile
- `README.md:134`: **CorePair** — отдельный backend-слой CoreIDE. Он отвечает за подключение устройств и агентов, а не за сам desktop-редактор.
- `README.md:148`: cd corepair-server
- `README.md:181`: Подробно: [android/README.md](android/README.md) и [corepair-server/README.md](corepair-server/README.md)
- `README.md:185`: - **Local-first по умолчанию:** CoreIDE работает локально; сетевые вызовы используются только для функций, которым они нужны (например, auth/pairing/heartbeat/MCP в связке с CorePair).
- `README.md:192`: - [corepair-server/README.md](corepair-server/README.md#ограничения-текущие) — текущие ограничения CorePair
- `README.md:221`: Артефакты и релизы: [GitHub Actions](https://github.com/nikitawcnu-bit/CoreIDE/actions) • [Releases](https://github.com/nikitawcnu-bit/CoreIDE/releases).
- `README.md:228`: - Desktop CoreIDE на Rust (`eframe/egui`): редактор с вкладками, открытие/сохранение файлов, подсветка синтаксиса (`syntect`), поиск по текущему файлу, command palette, базовые настройки и локальное сохранение состояний.
- `docs/USER_GUIDE.md:1`: ﻿# Руководство пользователя CoreIDE
- `docs/USER_GUIDE.md:3`: Краткое руководство по текущему состоянию CoreIDE (desktop-приложение на Rust + eframe/egui) и компаньону CorePair.
- `docs/USER_GUIDE.md:22`: Готовые сборки (когда доступны) публикуются в GitHub Releases: <https://github.com/nikitawcnu-bit/CoreIDE/releases>.
- `docs/USER_GUIDE.md:83`: Из интерфейса CoreIDE:
- `docs/USER_GUIDE.md:102`: - Windows: `%APPDATA%\CoreIDE\settings.json` (если задан `APPDATA`); запасной вариант — `%USERPROFILE%\.coreide\settings.json` (или `%HOME%\.coreide\settings.json`).
- `docs/USER_GUIDE.md:103`: - Linux: `$XDG_CONFIG_HOME/CoreIDE/settings.json` (если переменная задана и не пуста), иначе `~/.config/CoreIDE/settings.json`.
- `docs/USER_GUIDE.md:104`: - macOS: `~/Library/Application Support/CoreIDE/settings.json`.
- `docs/USER_GUIDE.md:105`: - Fallback (если ОС не определена веткой выше): `~/.coreide/settings.json`.
- `docs/USER_GUIDE.md:131`: cd corepair-server
- `docs/USER_GUIDE.md:146`: Подробности: `docs/COREPAIR.md` и `corepair-server/README.md`.
- `docs/USER_GUIDE.md:161`: - CoreIDE читает/сохраняет файлы как UTF-8 (с потерей некорректных последовательностей при чтении через `from_utf8_lossy`).
- `docs/USER_GUIDE.md:167`: - Запускайте из терминала, чтобы увидеть текст ошибки: `cargo run` или `./coreide`.
- `docs/PLATFORMS.md:17`: - Packaging/Linux: `packaging/linux/install.sh`, `packaging/linux/coreide.desktop`.
- `packaging/linux/README.md:1`: # CoreIDE ? Linux
- `packaging/linux/README.md:24`: 2. ?????????? ????? ? ?????? ????? ?????? `coreide`.
- `packaging/linux/README.md:30`: # ??????: target/release/coreide
- `packaging/linux/README.md:38`: bash packaging/linux/install.sh [????-?-coreide]
- `packaging/linux/README.md:41`: ???? ???? ?? ??????, ?????? ????? `target/release/coreide`.
- `packaging/linux/README.md:44`: - ?????? ? `~/.local/bin/coreide`
- `packaging/linux/README.md:45`: - `coreide.desktop` ? `~/.local/share/applications/`
- `packaging/linux/README.md:46`: - `assets/icon.svg` ? `~/.local/share/icons/hicolor/scalable/apps/coreide.svg`

### 3.4 Выявленные противоречия/риски

1. **Порт corepair-server: расхождение между server README и USER_GUIDE/PLATFORMS.**
   - Серьёзность: **средняя** (пользователь подключится не туда; фактический дефолт нужно считать по коду/README сервера).

2. **Путь настроек: формально согласован, но с оговоркой по платформам.**
   - `docs/USER_GUIDE.md:100`: `Файл `settings.json` (путь определяется в `settings_path()` в `src/main.rs`):`
   - `docs/USER_GUIDE.md:102`: `- Windows: `%APPDATA%\CoreIDE\settings.json` (если задан `APPDATA`); запасной вариант — `%USERPROFILE%\.coreide\settings.json` (или `%HOME%\.coreide\settings.json`).`
   - `docs/USER_GUIDE.md:103`: `- Linux: `$XDG_CONFIG_HOME/CoreIDE/settings.json` (если переменная задана и не пуста), иначе `~/.config/CoreIDE/settings.json`.`
   - `docs/USER_GUIDE.md:104`: `- macOS: `~/Library/Application Support/CoreIDE/settings.json`.`
   - `docs/USER_GUIDE.md:105`: `- Fallback (если ОС не определена веткой выше): `~/.coreide/settings.json`.`
   - `docs/PLATFORMS.md:9`: `| Windows 10/11 x86_64 (desktop) | CI: `check`/`test` на `windows-latest` (`.github/workflows/ci.yml`). Релиз: сборка на `windows-latest`, target `x86_64-pc-windows-msvc` (`.github/workflows/release.yml`). | `CoreIDE-windows-x64.zip` (+ `.sha256`, checksums). | Сборка `cargo build --release --locked`. Упаковка: `coreide.exe`, `LICENSE`, `README.md` (PowerShell `Compress-Archive`). Путь настроек: `%APPDATA%\CoreIDE\settings.json` (fallback: `%USERPROFILE%\.coreide\settings.json`, затем `~/.coreide/settings.json`). Открытие папки/пути в ОС: `cmd /C start "" <path>` (`src/main.rs`, `open_in_os` / `settings_path`). | Автоматической проверки на чистой Windows 10/11 вне CI нет; фактическая работоспособность зависит от окружения пользователя. Подпись/installer не оформлены в workflow. |`
   - `docs/PLATFORMS.md:10`: `| Linux x86_64 (desktop) | CI: `fmt`/`clippy`/`test`/`check` на `ubuntu-latest` (`.github/workflows/ci.yml`). Релиз: сборка на `ubuntu-latest`, target `x86_64-unknown-linux-gnu` (`.github/workflows/release.yml`). | `CoreIDE-linux-x64.tar.gz` (+ `.sha256`, checksums). | Системные зависимости для сборки: `pkg-config`, `libgtk-3-dev`, `libxcb-render0-dev`, `libxcb-shape0-dev`, `libxcb-xfixes0-dev`, `libxkbcommon-dev`, `libssl-dev` (CI/release, `apt-get`). Упаковка: `coreide` (chmod +x), `LICENSE`, `README.md`, `coreide.desktop` (берётся из `packaging/linux/coreide.desktop`, иначе генерируется минимальный), `assets/icon.svg` при наличии. Локальная установка: `packaging/linux/install.sh` (копирует в `~/.local/bin`, `~/.local/share/applications`, `~/.local/share/icons/hicolor/scalable/apps`, при наличии обновляет desktop database). Путь настроек: `$XDG_CONFIG_HOME/CoreIDE/settings.json` или `~/.config/CoreIDE/settings.json` (fallback `~/.coreide/settings.json`). Открытие папки/пути: `xdg-open <path>`. | Проверка в CI — Ubuntu; совместимость с другими дистрибутивами/DE не подтверждена отдельной матрицей. Нужны runtime-зависимости GTK3/X11/Wayland-окружения (на целевой системе). Пакеты deb/rpm/AppImage не собираются. |`
   - `docs/PLATFORMS.md:11`: `| macOS arm64 (desktop) | CI: отдельной macOS-сборки/тестов нет (CI только Ubuntu/Windows). Релиз: сборка на `macos-14`, target `aarch64-apple-darwin` (`.github/workflows/release.yml`). | `CoreIDE-macos-arm64.tar.gz` (+ `.sha256`, checksums). | Упаковка: `coreide` (chmod +x), `LICENSE`, `README.md`; sha256 через `sha256sum` или `shasum -a 256`. Путь настроек: `~/Library/Application Support/CoreIDE/settings.json` (fallback `~/.coreide/settings.json`). Открытие папки/пути: `open <path>` (`src/main.rs`). | Сборка проверяется только в GitHub Actions (`macos-14`), на реальном Mac не подтверждалась. Нет universal/x86_64 macOS артефакта, notarization/signing не настроены; возможны ограничения Gatekeeper при ручной установке. |`
   - Серьёзность: **низкая/инфо**. Все три документа называют `%APPDATA%/CoreIDE/settings.json` и `~/.config/coreide/settings.json`, но ни один не оговаривает macOS (`~/Library/Application Support/...`) явно; PLATFORMS упоминает macOS как платформу, но путь даёт Linux-стиль.

3. **Имя/наличие server артефакта.**
   - `corepair-server/README.md` описывает `cargo run -p corepair-server -- --listen ...` (из исходников).
   - `docs/USER_GUIDE.md`/`docs/PLATFORMS.md` дают ту же команду запуска из исходников; при этом release workflow не публикует server binary/docker image, а `corepair-server/Dockerfile` отсутствует.
   - Серьёзность: **средняя** (документированный server-mode не имеет установочного/релизного пути).

4. **Packaging/install путь в docs vs реальный релизный артефакт.**
   - `packaging/linux/README.md` предлагает скачать архив с Releases и/или собрать `cargo build --release --locked`, затем запустить `bash packaging/linux/install.sh`.
   - Но install.sh зависит от `packaging/linux/coreide.desktop` и `assets/icon.svg` по относительным путям; это работает из checkout, не из tar.gz с одним бинарём.
   - Серьёзность: **средняя** (инструкция установки "для релизного архива" неполная/ломкая).

5. **Разбитая кодировка/мусор в packaging/linux/coreide.desktop Comment.**
   - `packaging/linux/coreide.desktop:4`: `Comment=?????? ????? ??????????` (вопросительные знаки вместо текста).
   - Серьёзность: **низкая** (UX/качество пакета), но явный признак порчи текста.
## 4) Секреты и U+FFFD по репо

### 4.1 U+FFFD (символ замены)
- U+FFFD не найден (скан по текстовым файлам, исключая `.git/target/node_modules`).

Дополнительно (не U+FFFD, но порча текста): `packaging/linux/coreide.desktop:4` содержит `Comment=?????? ????? ??????????` — литералы `?` вместо текста.

### 4.2 Секреты / чувствительные токены (эвристика)
- `corepair-server/tests/api_integration.rs:315` [Bearer token literal] (серьёзность: **низкая/нужно подтвердить**): `.header(AUTHORIZATION, "Bearer not-a-real-token")`
- `corepair-server/tests/api_integration.rs:405` [Bearer token literal] (серьёзность: **низкая/нужно подтвердить**): `.header(AUTHORIZATION, "Bearer not-an-agent-token")`
- `corepair-server/tests/api_more_integration.rs:244` [Bearer token literal] (серьёзность: **низкая/нужно подтвердить**): `.header(AUTHORIZATION, "bearer not-a-real-token")`
- `corepair-server/tests/api_wave45_limits.rs:238` [Generic token assignment] (серьёзность: **низкая/нужно подтвердить**): `let password = "secr...REDACTED";`

Примечание: совпадения по `password/token/secret` — эвристика; требуется ручная верификация на ложноположительные (имена полей, тесты, примеры).
## 5) Консолидированный список находок (файл:строка, серьёзность)

- **[HIGH]** `packaging/server/* (отсутствует)` — Каталог `packaging/server/` отсутствует, хотя в задаче указан как объект проверки. Нет серверных packaging-артефактов.
- **[HIGH]** `corepair-server/Dockerfile (отсутствует)` — Dockerfile для corepair-server отсутствует. Док/операционный сценарий контейнеризации не подтверждён артефактом.
- **[HIGH]** `.github/workflows/release.yml: (нет corepair/docker)` — Release workflow собирает только desktop `coreide` (windows/linux/macos). Нет сборки/публикации `corepair-server` бинаря или Docker image.
- **[MED]** `corepair-server/src/main.rs:18` — Фактический дефолт порта сервера `DEFAULT_PORT=8787` (`COREPAIR_PORT` env).
- **[MED]** `corepair-server/README.md:11` — Server README заявляет `Default listen: 0.0.0.0:8787` — соответствует коду.
- **[MED]** `docs/USER_GUIDE.md:173` — USER_GUIDE показывает запуск `--listen 127.0.0.1:3000` (пример), но не называет фактический дефолт 8787; пользователь может спутать пример с дефолтом.
- **[MED]** `docs/PLATFORMS.md:95` — PLATFORMS показывает `--listen 127.0.0.1:3000` как "Run (LAN mode):" без явного указания дефолта 8787.
- **[MED]** `README.md:100` — README тоже даёт пример с `127.0.0.1:3000`, дефолт 8787 не упомянут в корневом README.
- **[MED]** `packaging/linux/install.sh:8-36` — install.sh предполагает структуру репо (рядом `coreide.desktop` и `../../assets/icon.svg`). Для релизного tar.gz с одним бинарём установка сломается (нет desktop/icon) — сценарий "скачал архив -> запустил install.sh" не замкнут.
- **[MED]** `packaging/linux/README.md:32-37` — Инструкция Linux смешивает runtime и build deps (`*-dev`, `pkg-config`) без разделения; на чистой Ubuntu для запуска релизного бинаря это вводит в заблуждение.
- **[LOW]** `packaging/linux/coreide.desktop:4` — `Comment=?????? ????? ??????????` — битая/неперекодированная строка (мусорные `?`, не U+FFFD).
- **[LOW]** `docs/PLATFORMS.md:48` — Путь настроек указан как `%APPDATA%/CoreIDE/settings.json` и `~/.config/coreide/settings.json`; macOS перечислена как платформа, но macOS-специфичный путь (`~/Library/Application Support/...`) не указан (возможное расхождение ожиданий).
- **[INFO]** `.github/workflows/release.yml (yaml)` — YAML парсится успешно (`yaml.safe_load`).
- **[INFO]** `packaging/linux/install.sh (bash -n)` — `bash -n` exit 0 (синтаксис OK).
- **[INFO]** `Cargo.toml:2 / release.yml matrix` — Имя бинаря совпадает: Cargo `coreide` -> release `coreide`/`coreide.exe`, артефакты `CoreIDE-{windows-x64,linux-x64,macos-arm64}`.

## 6) Точечные доказательства (порт/команды)

- `corepair-server/README.md:24`: `По умолчанию сервер слушает `0.0.0.0:8787` (порт меняется через `COREPAIR_PORT`).`
- `corepair-server/README.md:29`: `curl http://127.0.0.1:8787/health`
- `corepair-server/README.md:30`: `curl http://127.0.0.1:8787/info`
- `corepair-server/README.md:34`: `- локально: `http://127.0.0.1:8787/mobile``
- `corepair-server/README.md:35`: `- с телефона в той же LAN: `http://<PC_IP>:8787/mobile``
- `corepair-server/README.md:41`: `- `COREPAIR_PORT` — порт HTTP (по умолчанию `8787`).`
- `corepair-server/README.md:56`: `$env:COREPAIR_PORT="8787"`
- `corepair-server/README.md:165`: `curl -X POST http://127.0.0.1:8787/mcp \`
- `corepair-server/README.md:171`: `curl -X POST http://127.0.0.1:8787/mcp \`
- `docs/USER_GUIDE.md:135`: `По умолчанию сервер слушает `0.0.0.0:8787`.`
- `docs/USER_GUIDE.md:138`: `- `http://127.0.0.1:8787/health``
- `docs/USER_GUIDE.md:139`: `- `http://127.0.0.1:8787/info``
- `docs/USER_GUIDE.md:140`: `- `http://127.0.0.1:8787/mobile``
- `docs/USER_GUIDE.md:141`: `- `http://127.0.0.1:8787/mcp``
- `docs/USER_GUIDE.md:142`: `- `ws://127.0.0.1:8787/ws``
- `README.md:152`: `По умолчанию сервер слушает `0.0.0.0:8787`.`
- `README.md:157`: `curl http://127.0.0.1:8787/health`
- `README.md:158`: `curl http://127.0.0.1:8787/info`
- `README.md:163`: `- Health: `http://127.0.0.1:8787/health``
- `README.md:164`: `- Info: `http://127.0.0.1:8787/info``
- `README.md:165`: `- Mobile web: `http://127.0.0.1:8787/mobile``
- `README.md:166`: `- MCP: `http://127.0.0.1:8787/mcp``
- `README.md:167`: `- WebSocket: `ws://127.0.0.1:8787/ws``

## 7) Что не проверялось / ограничения
- Реальная сборка/запуск на чистой Ubuntu не выполнялись (ментальный прогон по артефактам/скриптам).
- `gh`/релизные ассеты на GitHub не сверялись онлайн; проверен только локальный `release.yml`.
- Скан секретов эвристический; ложноположительные возможны, но явных утечек (private key/AWS/GH token) не найдено.
