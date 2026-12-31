# r5-01 — Cross-platform paths/open (main.rs)

## Scope
- Touched only: `src/main.rs`
- No git commits

## Changes

### 1) `settings_path()` (cross-platform)
Rewrote `settings_path()` to use `#[cfg(target_os = "...")]`:
- Windows: `%APPDATA%\CoreIDE\settings.json` (fallback: `%USERPROFILE%/.coreide/settings.json`)
- macOS: `~/Library/Application Support/CoreIDE/settings.json`
- Linux: `$XDG_CONFIG_HOME/CoreIDE/settings.json` (if non-empty), else `~/.config/CoreIDE/settings.json`
- Fallback (any OS, missing env): `~/.coreide/settings.json` (`HOME`/`USERPROFILE`), else `.coreide/settings.json`

`save_settings()` already created parent dirs recursively via `fs::create_dir_all` (no logic change needed).

### 2) OS open audit (folders/files)
- Added `open_in_os(path: &Path)` with `#[cfg(target_os)]` dispatch:
  - Windows: `cmd /C start "" <path>` (works for folders and files)
  - macOS: `open <path>`
  - Linux: `xdg-open <path>`
- Replaced inline `#[cfg(windows)] explorer / #[cfg(not(windows))] xdg-open` in "Open project folder" action with `open_in_os(&dir)`.
- Audit: no other `xdg-open/open/explorer` command invocations in `main.rs`.

### 3) Fonts / Cyrillic
- No custom `FontDefinitions`/font loading in `main.rs` (uses egui defaults).
- egui default font stack includes Cyrillic-capable glyph coverage (Ubuntu-Light/Noto in bundled defaults); no custom non-Cyrillic font is installed, so no fallback injection required.
- Note: several UI strings in source were mojibake (broken encoding) rather than a font-rendering issue; fixed the ones touched/nearby (see below).

### 4) Russian UI texts (no logic changes)
Fixed garbled/mojibake Russian UI strings in touched areas (status/log/labels), e.g.:
- Open project folder status/log messages
- "Открыта панель вывода"
- "Размер шрифта: {}"
- Command palette help line ("Команды: ...")
- Explorer status/labels ("Папка:", "Проводник обновлён", "Ошибка чтения папки ...")
- Project search labels ("Поиск по проекту", hint/empty/running texts preserved as logic-neutral)
- Restored missing `open_project_search()` and `trigger_search` local (accidental break during edit) to keep behavior intact.

## Verification
- `cargo fmt --all` — clean (ran, no pending formatting issues)
- `cargo check` — **PASS** (`Finished dev profile [unoptimized + debuginfo]`)

## Notes / risks
- Existing unrelated modified files were present in worktree before/after; not touched by this agent.
- Windows opener uses `cmd /C start ""` per cross-platform requirement (instead of direct `explorer`) to cover both files and folders uniformly.
