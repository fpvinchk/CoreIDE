# r5-09 — Platforms doc

## Что сделано
- Создан `docs/PLATFORMS.md` (UTF-8) с таблицей поддержки платформ по фактам репозитория.

## Источники, использованные в проверке
- Workflows: `.github/workflows/ci.yml`, `.github/workflows/release.yml`, `.github/workflows/android.yml`.
- Packaging: `packaging/linux/install.sh`, `packaging/linux/coreide.desktop`.
- Desktop-код: `src/main.rs` (`settings_path`, `open_in_os`).
- Android: `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`.
- Контекст: `README.md`.

## Зафиксированные факты (кратко)
- Windows: CI `check/test` на `windows-latest`; release build на `windows-latest`, target `x86_64-pc-windows-msvc`, артефакт `CoreIDE-windows-x64.zip` (+sha256).
- Linux: CI `fmt/clippy/check/test` на `ubuntu-latest`; release build на `ubuntu-latest`, target `x86_64-unknown-linux-gnu`, артефакт `CoreIDE-linux-x64.tar.gz`; GTK/xcb/xkbcommon/ssl deps в workflow; install.sh + .desktop есть.
- macOS: в CI отдельной macOS job нет; release build на `macos-14`, target `aarch64-apple-darwin`, артефакт `CoreIDE-macos-arm64.tar.gz`.
- Android: отдельный workflow `Android Debug APK` (ubuntu-latest, JDK 17, Gradle 8.7, SDK 34/build-tools 34.0.0, `:app:assembleDebug`); debug APK артефакт из Actions. `minSdk=26`, `targetSdk/compileSdk=34`, `com.coreide.corepair`.

## Ограничения / примечания
- В `docs/PLATFORMS.md` явно отмечено отсутствие подтверждения на реальном Mac/Android-устройстве и ограниченность CI-матрицы.
- Во время сессии workflow-файлы в рабочем дереве были в изменённом состоянии (`git status` показывал изменения в `.github/workflows/*`); содержимое также менялось во время чтения (вероятно внешние параллельные процессы). Документ основан на фактах, прочитанных из текущих файлов репозитория на момент создания.
- Git commit не выполнялся.
