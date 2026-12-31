# R4-83 — Meta/preview polish для docs/index.html

## Задача
Проверить и дополнить meta/preview-теги в `docs/index.html` (description, Open Graph, Twitter Card, favicon, при необходимости canonical), не ломая контент и кодировку.

## Что сделано
- Проверен `<head>` страницы `docs/index.html`.
- `meta name="description"` уже был на месте (актуальный, соответствует продукту) — оставлен без изменений по смыслу/тексту.
- Favicon уже был подключён: `<link rel="icon" href="./icon.svg" type="image/svg+xml" />` — оставлен, дублировать не стал.
- Добавлены meta-теги для превью/шеринга:
  - `link rel="canonical"` → `https://nikitawcnu-bit.github.io/CoreIDE/`
  - `meta property="og:type"` = `website`
  - `meta property="og:locale"` = `ru_RU`
  - `meta property="og:title"` = `CoreIDE — настольная IDE на Rust`
  - `meta property="og:description"` (совпадает с description)
  - `meta property="og:url"` = `https://nikitawcnu-bit.github.io/CoreIDE/`
  - `meta property="og:image"` = `https://nikitawcnu-bit.github.io/CoreIDE/screenshots/coreide-preview.svg`
  - `meta property="og:image:alt"` = `CoreIDE — превью интерфейса настольной IDE`
  - `meta name="twitter:card"` = `summary_large_image`
  - `meta name="twitter:title"` (совпадает с title)
  - `meta name="twitter:description"` (совпадает с description)
  - `meta name="twitter:image"` (тот же preview-asset)

## Почему og:image абсолютный
Для `og:image`/`twitter:image` указан абсолютный URL на GitHub Pages (`https://nikitawcnu-bit.github.io/CoreIDE/screenshots/coreide-preview.svg`), чтобы превью корректно подхватывалось внешними краулерами (Telegram, X/Twitter, Slack и т.п.). Файл превью существует в репозитории: `docs/screenshots/coreide-preview.svg`.

## Проверки
- Файл `docs/screenshots/coreide-preview.svg` присутствует.
- `docs/icon.svg` присутствует, favicon-ссылка в `<head>` сохранена.
- Кодировка файла: UTF-8, без `U+FFFD`/битых последовательностей (проверено чтением байтов и декодированием UTF-8).
- Переводы строк сохранены в исходном стиле (LF, как в версии из git HEAD).
- Контент страницы не менялся (правка только в `<head>`: добавление meta/link-тегов).

## Ограничения / примечания
- `summary_large_image` выбран как безопасный дефолт для Twitter Card; сам preview — SVG (как указано в задаче). Если понадобится максимальная совместимость с платформами, которые не любят SVG для social-preview, стоит дополнительно добавить PNG-версию превью (это уже отдельное изменение ассета, не делал).
- Git commit не создавался (по правилу задачи).
- Другие изменения в рабочем дереве (от других агентов) не трогал.

## Затронутые файлы
- `docs/index.html` (meta/preview/canonical в `<head>`)
- `docs/agent-reports/r4-83-site-meta.md` (этот отчёт)
