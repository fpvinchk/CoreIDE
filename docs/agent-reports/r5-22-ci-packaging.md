# r5-22 — CI packaging sanity job

## Что сделано
- В `.github/workflows/ci.yml` добавлен job `packaging` (`ubuntu-latest`, timeout 10 min) без изменений существующих jobs (`fmt`, `check`, `clippy`, `test`, `repo-sanity`).

## Проверки в job `packaging`
1. `bash -n packaging/linux/install.sh` — синтаксис shell-скрипта установщика.
2. Python-проверка `packaging/linux/coreide.desktop`: наличие `[Desktop Entry]` и ключей `Exec`, `Name`, `Categories` (простой парсер, без `desktop-file-validate`).
3. Валидация XML через `xml.etree.ElementTree.parse` для:
   - `docs/screenshots/coreide-preview.svg`
   - `docs/icon.svg`
4. Валидация YAML через `yaml.safe_load` для:
   - `.github/workflows/release.yml`
   - `.github/workflows/android.yml`
   (при отсутствии PyYAML на runner выполняется `pip install pyyaml`).

## Проверка
- Локально подтверждено: все целевые файлы существуют.
- `python yaml.safe_load` для обновлённого `.github/workflows/ci.yml` — OK (валидный YAML).

## Ограничения
- Коммиты не создавались (по инструкции).
- Существующие jobs не менялись.
