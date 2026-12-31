# r5-07 — Секция «Скачать» на лендинге

## Что сделано
- Переработана секция `#download` в `docs/index.html`.
- Добавлены 4 карточки платформ в сетке `grid two` (2×2), в стиле существующих glass/card-компонентов:
  - **Windows** (x64, `.zip`, Windows 10+) — ссылка на `https://github.com/nikitawcnu-bit/CoreIDE/releases`.
  - **Linux** (x64, `.tar.gz + install.sh`, glibc/x86_64) — ссылка на `https://github.com/nikitawcnu-bit/CoreIDE/releases`.
  - **macOS** (arm64, релизный архив, Apple Silicon) — ссылка на `https://github.com/nikitawcnu-bit/CoreIDE/releases`.
  - **Android** (Android 8.0+, APK/исходники) — ссылки на `https://github.com/nikitawcnu-bit/CoreIDE/tree/main/android` и `https://github.com/nikitawcnu-bit/CoreIDE/actions`.
- В каждой карточке: эмодзи-глиф (иконка), короткое описание, требования/формат/платформа, кнопка(и) действия.
- Сохранён блок «Сборка из исходников» (Cargo) под карточками платформ; текст очищен и приведён к нормальному UTF-8.
- Якорь `id="download"` и заголовок секции сохранены, существующие ссылки (`#download`, nav/hero) не менялись.

## Ограничения / примечания
- Замена выполнена точечно (только секция `#download`), остальная разметка/стили не трогались.
- В остальной части `index.html` присутствует pre-existing повреждённая кодировка (моjibake) — не тронута, чтобы не ломать файл вне задачи. Вставленный блок — чистый UTF-8, без `U+FFFD`/`????`.
- Git commit не выполнялся.

## Проверка
- Байтовая проверка: новая секция на месте (`id="download"`, 4 карточки, ссылки на releases/android/actions).
- Временные скрипты/файлы (`tmp_fix_dl.py`, `tmp_dl*.txt`) удалены.
