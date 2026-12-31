# R4-85 — Android финальная проверка №2 (Manifest / strings)

## Область
Проверялись только:
- `android/app/src/main/AndroidManifest.xml`
- `android/app/src/main/res/values/strings.xml`

## Чеклист

### 1) Label использует `@string/app_name`
- **Статус:** OK.
- В `AndroidManifest.xml`: `android:label="@string/app_name"` (application-level).
- Дополнительных hardcoded label не обнаружено.

### 2) `strings.xml` содержит `app_name` и `app_name_long` корректно
- **Статус:** OK (после точечной правки кодировки/текста).
- `app_name` = `CorePair` (корректно).
- `app_name_long` = `CorePair - компаньон CoreIDE` (присутствует, корректно).
- `app_description` также присутствует и приведён к читаемому UTF-8 тексту (не ломает структуру).

**Что было обнаружено:** в исходной версии `strings.xml` русские строки (комментарий, `app_name_long`, `app_description`) были в битой кодировке (mojibake), хотя ключи и `app_name` были верными.  
**Что сделано:** файл переписан в корректной UTF-8 кодировке с теми же ключами/смыслом значений; XML валиден (проверено парсингом).

### 3) Permissions только `INTERNET` (и ничего лишнего)
- **Статус:** OK.
- В манифесте ровно один permission: `android.permission.INTERNET`.
- Других `<uses-permission>`, `<uses-feature>` и лишних разрешений нет.

## Валидация
- `python -c "import xml.etree.ElementTree as ET; ET.parse('android/app/src/main/res/values/strings.xml'); print('XML OK')"` → `XML OK`.
- Ручная проверка `AndroidManifest.xml`: label ссылается на `@string/app_name`, permission только INTERNET.

## Изменённые файлы
- `android/app/src/main/res/values/strings.xml` — исправлена битая кодировка русских строк (ключи/структура сохранены).
- `docs/agent-reports/r4-85-android-final2.md` — этот отчёт.

## Не менялось / ограничения
- `AndroidManifest.xml` не менялся (уже соответствовал пунктам 1 и 3).
- Секреты не добавлялись.
- `git commit` не выполнялся.
- Наблюдение (вне обязательной правки): комментарий в `AndroidManifest.xml` также содержит mojibake, но по условию задачи правка не требовалась и изменения вносились минимально; функционально на пункты 1/3 не влияет.
