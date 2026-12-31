# r5-12 — main.rs: OS/open + CRLF save fixes

## Что сделано

### 1) `open_in_os()` (Windows)
- Файл: `src/main.rs` (`fn open_in_os`, ~4582+).
- Было: `cmd /C start "" <path>` через `Command::new("cmd")` — ломается на спецсимволах/кавычках.
- Стало (Windows): `Command::new("explorer").arg(path).spawn()`.
- macOS (`open`) и Linux (`xdg-open`) без изменений.

### 2) Сохранение с сохранением переводов строк (CRLF/LF)
- Файл: `src/main.rs`.
- Добавлен `enum LineEnding { Lf, CrLf }` с:
  - `detect(text)` — определяет исходный EOL (`\r\n` => `CrLf`, иначе `Lf`).
  - `apply(content)` — нормализует контент к исходному EOL перед записью.
- В `EditorTab` добавлено поле `line_ending: LineEnding`.
- `EditorTab::from_path()` определяет и сохраняет исходный EOL файла.
- `EditorTab::untitled()` использует `LineEnding::Lf` (новый текст — как есть/по умолчанию LF).
- `write_tab_to_path()` перед записью применяет `line_ending.apply(&content)` (атомарная запись и fallback пишут уже нормализованный контент).
- Итог: если исходник был CRLF, при сохранении пишется CRLF; новый текст сохраняется без принудительной конвертации в CRLF.

## Ограничения / примечания
- Внесены только точечные правки в `src/main.rs` (без крупных рефакторингов).
- `cargo fmt` отформатировал `src/main.rs` (в т.ч. переводы строк исходника по стилю форматтера); логика сохранения EOL для редактируемых файлов реализована в коде.

## Проверки
- `cargo check` — PASS (`Finished dev profile ...`).
- `cargo fmt` — PASS (выполнен).

## Изменённые файлы
- `src/main.rs`
- `docs/agent-reports/r5-12-main-os-fixes.md`
