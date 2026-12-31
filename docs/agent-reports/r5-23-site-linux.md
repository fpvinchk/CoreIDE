# r5-23 — Сайт: Linux quickstart + FAQ

## Что сделано

**Файл:** `docs/index.html` (единственный изменённый файл).

### 1) Quickstart / установка — явный Linux-подраздел
В карточке скачивания (секция `#quickstart`) расширен блок Linux:
- зависимости GTK3: `libgtk-3-dev libxcb-render0-dev libxcb-shape0-dev libxcb-xfixes0-dev libxkbcommon-dev`;
- сборка: `cargo build --release`;
- установка: `bash packaging/linux/install.sh`;
- запуск: `./target/release/coreide`;
- сохранена ссылка на релиз (`.tar.gz` + `install.sh`, x64).

### 2) FAQ — 3 новых вопроса
В секцию `#faq` добавлены карточки:
- «Есть ли Linux-сборка?» — да, в Releases есть `.tar.gz` (x64) и `install.sh`.
- «Где хранятся настройки?» — по ОС: Windows `%APPDATA%\CoreIDE\` (или папка рядом с exe), Linux `~/.config/coreide/`, macOS `~/Library/Application Support/CoreIDE/`.
- «Как запустить CorePair?» — `cargo run -p corepair-server` (порт 3000 по умолчанию), в IDE — панель CorePair / веб-клиент `/mobile`.

### 3) Проверка mojibake
- `U+FFFD` (replacement char): 0.
- Последовательности `???` (признак битой перекодировки): 0.
- Проверка поиском подтверждает наличие всех вставленных строк (Linux-команды, 3 FAQ-вопроса, пути настроек).

## Ограничения / примечания
- Изменения только в `docs/index.html`; стиль/разметка существующих блоков сохранены.
- `git commit` не выполнялся.
- Временная консольная проблема (CP866/Powershell mangling) при первой вставке была выявлена проверкой и исправлена в том же проходе; финальное состояние файла чистое (UTF-8, без U+FFFD).
