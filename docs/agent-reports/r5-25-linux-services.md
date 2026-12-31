# r5-25: Linux uninstall + corepair-server systemd

## Созданные файлы

- `packaging/linux/uninstall.sh`
- `packaging/server/corepair-server.service`
- `packaging/server/README.md`

## Что сделано

### 1) `packaging/linux/uninstall.sh`
- Bash-скрипт с `set -euo pipefail`, без `sudo`.
- Удаляет те же пользовательские артефакты, что ставит `packaging/linux/install.sh`:
  - `$HOME/.local/bin/coreide`
  - `$HOME/.local/share/applications/coreide.desktop`
  - `$HOME/.local/share/icons/hicolor/scalable/apps/coreide.svg`
- После удаления вызывает `update-desktop-database "$APPS_DST"` (если команда есть), как и install-скрипт.

### 2) `packaging/server/corepair-server.service`
- Systemd unit-шаблон для `corepair-server`.
- `WorkingDirectory=/opt/coreide` (placeholder; путь деплоя/checkout задаётся на хосте).
- `ExecStart=corepair-server` (ожидается бинарь в PATH; в README есть вариант с абсолютным путём).
- `Restart=on-failure`, `Type=simple`, `WantedBy=multi-user.target`.
- `User=` намеренно не задан (комментарий в unit: задать service user/group при деплое).
- Порт задаётся через `Environment=COREPAIR_PORT=8787`.

### 3) `packaging/server/README.md`
- Инструкции по установке юнита, запуску/управлению и просмотру логов (`journalctl`).
- Факты сверены по коду.

## Факты по коду (порт/конфиг)

Источник: `corepair-server/src/main.rs`.

- Имя бинаря: `corepair-server` (`corepair-server/Cargo.toml`).
- Порт: `read_port_from_env("COREPAIR_PORT", DEFAULT_PORT)` (строка с конфигом: `port: read_port_from_env("COREPAIR_PORT", DEFAULT_PORT)`).
- Дефолт: `const DEFAULT_PORT: u16 = 8787;`.
- `COREPAIR_PORT` пустой/невалидный/`0` -> warning и fallback на дефолтный порт.
- Bind: `TcpListener::bind(SocketAddr::from(([0, 0, 0, 0], config.port)))` (слушает `0.0.0.0:<port>`).
- Env `PORT` кодом не читается; используется `COREPAIR_PORT`.
- Также из env читается `COREPAIR_CORS_ORIGINS` (CSV, опционально).

## Проверки

- `bash -n packaging/linux/uninstall.sh` -> `SYNTAX_OK` (через `cmd /c`).
- Файлы созданы:
  - `packaging/linux/uninstall.sh` (478 B)
  - `packaging/server/corepair-server.service` (1172 B)
  - `packaging/server/README.md` (2403 B)

## Ограничения / примечания

- `uninstall.sh` удаляет только пользовательские файлы из `~/.local/...` (симметрично install.sh), без системных путей и без `sudo`.
- Systemd unit — шаблон: перед использованием нужно выставить `WorkingDirectory` и (при необходимости) `User`/путь к бинарю/порт/доп. env (`COREPAIR_CORS_ORIGINS` и др. по окружению).
- Git commit не выполнялся.