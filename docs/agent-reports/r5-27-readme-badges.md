# r5-27 — README badges + установка (Linux)

## Что сделано
- Обновлены бейджи в шапке `README.md`.
- В секции `Установка -> Linux` добавлены ссылки на `packaging/server` (systemd CorePair) и `packaging/linux/uninstall.sh`.
- Проверены локальные ссылки в `README.md`.

## Бейджи (шапка)
Добавлены/приведены к требуемому набору:
- CI (`ci.yml`) — `https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/ci.yml/badge.svg`
- Release (`release.yml`) — `https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/release.yml/badge.svg`
- Android APK (`android.yml`) — `https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/android.yml/badge.svg`
- Pages (`pages.yml`) — `https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/pages.yml/badge.svg`
- License Apache-2.0 — shields.io (`license-Apache--2.0-blue`)
- Rust — shields.io (`rust-stable-orange`)

Формат workflow-бейджей соответствует: `https://github.com/nikitawcnu-bit/CoreIDE/actions/workflows/<file>/badge.svg`.

## Установка (Linux)
В `README.md` (секция Linux) добавлено:
- ссылка на установщик: [`packaging/linux/install.sh`](../../packaging/linux/install.sh)
- ссылка на удаление: [`packaging/linux/uninstall.sh`](../../packaging/linux/uninstall.sh)
- ссылка на systemd CorePair: [`packaging/server/`](../../packaging/server/README.md) и юнит [`corepair-server.service`](../../packaging/server/corepair-server.service)

## Проверка локальных ссылок README
Проверка: все локальные markdown-ссылки из `README.md` (без `http/https/mailto/#`) разрешаются в существующие файлы/каталоги.

Результат: `MISSING=0` (проверено скриптом по `README.md`).

Проверенные packaging-ссылки (существуют):
- `packaging/linux/install.sh` — есть
- `packaging/linux/uninstall.sh` — есть
- `packaging/server/README.md` — есть
- `packaging/server/corepair-server.service` — есть

TODO по packaging-ссылкам: нет (файлы уже созданы).

## Ограничения
- `git commit` не выполнялся.
- Изменён только `README.md` + создан отчёт.
