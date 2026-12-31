# r5-08 — Android workflow: artifact upload + README trigger

## Scope
- Edited only: `.github/workflows/android.yml`
- No other files changed. No git commit.

## Changes

### 1) Upload debug APK artifact (updated existing step)
- Step: `Upload APK artifact` (`actions/upload-artifact@v4`)
- `name`: `corepair-debug.apk` (was `CoreIDE-android-debug-apk`)
- `path` now includes requested glob: `android/app/build/outputs/apk/debug/*.apk`
- Kept existing copied outputs as extra paths (non-breaking): `android/CoreIDE-android-debug.apk`, `android/CoreIDE-android-debug.apk.sha256`
- `retention-days`: `30` (was `14`)
- `if-no-files-found: error` preserved

### 2) Triggers: added `android/README.md`
- Added `android/README.md` to `on.push.paths`
- Added `android/README.md` to `on.pull_request.paths`
- Existing paths (`android/**`, `.github/workflows/android.yml`) preserved.

### 3) Publication/notes step
- No publication/notes/release step exists at the end of the workflow, so nothing to append.
- APK availability is already explicit via the `Upload APK artifact` step (name + artifact upload).

## Validation
- YAML parse: `yaml.safe_load(...)` => OK.
- Existing validation/build/verify steps not modified.

## Notes / risk
- Artifact name uses the requested literal `corepair-debug.apk`.
- Upload path includes both the requested build-output glob and the verify step's copied APK+SHA256 to avoid regressions.
