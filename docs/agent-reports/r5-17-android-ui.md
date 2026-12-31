# r5-17 — Android UI (Material You + Liquid Glass)

## Зона
- `android/app/src/main/java/com/coreide/corepair/ui/Theme.kt`
- `android/app/src/main/java/com/coreide/corepair/ui/CorePairApp.kt`
- `android/app/src/main/java/com/coreide/corepair/ui/Screens.kt`
- `AppViewModel.kt` не менялся (логика не тронута)

## Что сделано
- **Карточки/поверхности**: `GlassPanel` сохранён как единая glass-поверхность (RoundedCornerShape 24dp, мягкая тень 2/4dp, tonal container, specular highlight, градиентная рамка). Заголовок усилен (`titleLarge`) для иерархии.
- **Кнопки**: добавлены UI-хелперы `PrimaryGlassButton`, `SecondaryGlassButton`, `GhostGlassButton` (RoundedCornerShape 16dp, высота 52dp, min touch target 48dp, tonal/outlined цвета, мягкое elevation). В `Screens.kt` массово заменены `Button/OutlinedButton/TextButton` на эти хелперы (без изменения сигнатур экранов).
- **Состояния loading/error/idle**: `EmptyState` переработан в аккуратный центрированный блок с tonal-иконкой в контейнере, заголовком и русским поясняющим текстом + action-кнопка. Существующие русские empty-сценарии (агенты: нет входа/ошибка/пусто) сохранены. Ошибочный баннер в `CorePairApp` стал мягче (20dp, увеличенные отступы).
- **Переходы/анимация**: баннер ошибки обёрнут в `AnimatedVisibility` (`fadeIn/Out + expand/shrinkVertically`). `StatusPill` получил плавную смену цвета через `animateColorAsState`; русские статусы нормализованы («Загрузка», «Ошибка», «Сопряжение», «Вход выполнен», «Подключено», «Не подключено»).
- **Палитра**: сохранён существующий подход — Material You dynamic color на Android 12+ (`dynamicDark/LightColorScheme`) с branded Liquid Glass fallback; семантические цвета (`cp*`) используются в UI.

## Ограничения / примечания
- Сигнатуры публичных экранов/VM не менялись.
- Текстовые поля получили скругление точечно (где совпал паттерн); остальное — в рамках существующего Material3 стиля.
- `git commit` не выполнялся.

## Проверка
- Баланс фигурных скобок (python): `Theme.kt=0`, `CorePairApp.kt=0`, `Screens.kt=0`, `AppViewModel.kt=0`.
- Сборка/Gradle в этом проходе не запускалась (не требовалось заданием; изменения только в Compose UI).
