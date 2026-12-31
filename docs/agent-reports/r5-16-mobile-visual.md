# r5-16 — mobile web visual polish

**Файл:** `corepair-server/static/mobile.html` (только CSS, JS не тронут).

## Изменения

1. **Glass-карточки усилены (`.glass`, `.glass-soft`, `.card`)**
   - `.glass`: blur усилен до `24px saturate(150%)`, добавлены мягкие inset-подсветки (`inset 0 1px 0 ...`, `inset 0 0 0 1px ...`) поверх `var(--shadow)`.
   - `.glass-soft`: blur `16px saturate(135%)`, добавлена мягкая тень + inset-подсветка.
   - `.card`: сохранён glass-стиль (карточки используют класс `glass`), усилена верхняя линия-блик (`::before`), добавлен аккуратный hover-lift (`translateY(-1px)`) с усиленной тенью.
   - Добавлены светлые overrides для `.glass`, `.glass-soft`, `.card:hover` (корректные тени/подсветки в light theme).

2. **Плавные переходы 150–250ms**
   - `.btn`: переходы нормализованы до `180–200ms` (`transform/filter/box-shadow/background/border-color/color`, cubic-bezier для transform).
   - `.card`: `transition: transform/box-shadow/border-color 180ms`.
   - `.glass` / `.glass-soft`: transition на shadow/border/background (через `var(--transition)`, 180ms).
   - `.nav-btn` уже использовал `var(--transition)` (180ms) — без изменений логики, табы плавные.
   - `.footer a`: добавлен transition 180ms (цвет/фон).

3. **Тач-таргеты >= 44px**
   - Проверены основные контролы: `.btn` min-height 48px, `.btn.small` 44px, `.icon-btn` 46x46, `.nav-btn` min-height 46px, поля ввода min-height 48px, кнопки server-bar 46px.
   - `.pill`: добавлен `min-height: 44px` (кликабельные pill/copyable удобнее тапать).
   - `.pill .v.copyable`: выровнен как inline-flex с min-height 24px внутри pill 44px.
   - `.footer a`: `min-height: 44px` + padding для удобного тапа.

4. **Градиентный фон (стиль сайта)**
   - Dark `--bg-image` усилен аккуратным многослойным градиентом (blue/violet/teal + мягкий центральный glow) поверх базового вертикального градиента `#132a4f -> #0a1730 -> #070d1a`.
   - Светлая тема не ломалась; существующий light gradient сохранён.

## Проверки

- JS не менялся (только CSS/структура в `<style>` и классовых стилях).
- `node --check` не применялся (HTML-файл; JS не редактировался).
- UTF-8 проверка: `U+FFFD` отсутствует (проверено чтением файла как UTF-8).
- Русские тексты не изменялись.

## Ограничения

- Визуальная проверка в браузере/на устройстве из этого запуска не выполнялась (только статическая правка CSS).
