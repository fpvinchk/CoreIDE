# r5-06 — Платформенные заметки в USER_GUIDE

## Что сделано
Дополнен `docs/USER_GUIDE.md` (без изменения других файлов кода/доков):
- добавлен подраздел «Зависимости Linux (для запуска/сборки)» в раздел установки;
- добавлен подраздел «Открытие папки в системном файловом менеджере» (Explorer / xdg-open / open) в раздел про открытие папки/файлов;
- добавлен подраздел «Где хранятся настройки» с путями `settings.json` по платформам (по `settings_path()`);
- добавлен раздел «11. Решение проблем» (нет `cargo` в PATH, не открылась папка, кириллица, Linux-зависимости).

## Факты (по коду / репозиторию)
- `src/main.rs`, `settings_path()`:
  - Windows: `%APPDATA%\CoreIDE\settings.json` (если задан `APPDATA`); fallback `%USERPROFILE%\.coreide\settings.json` или `%HOME%\.coreide\settings.json`.
  - Linux: `$XDG_CONFIG_HOME/CoreIDE/settings.json` (если задан и не пуст), иначе `~/.config/CoreIDE/settings.json`.
  - macOS: `~/Library/Application Support/CoreIDE/settings.json`.
  - Fallback: `~/.coreide/settings.json`.
- `src/main.rs`, обработчик `open_folder`: на Windows запускается `explorer <dir>`; на не-Windows — `xdg-open <dir>` (через `std::process::Command::spawn()`).
- Linux-зависимости для сборки/запуска подтверждены `README.md` и `.github/workflows/ci.yml`: `pkg-config libgtk-3-dev libxcb-render0-dev libxcb-shape0-dev libxcb-xfixes0-dev libxkbcommon-dev libssl-dev`.

## Ограничения / примечания
- Документированы фактические ветки кода: для macOS в коде сейчас используется не-Windows ветка (`xdg-open`), поэтому это явно отмечено в руководстве.
- Git commit не выполнялся.
- Изменён только `docs/USER_GUIDE.md` (+ создан этот отчёт).
