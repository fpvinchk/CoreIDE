# r5-03 — Release packaging (desktop)

## Scope
- Edited only: `.github/workflows/release.yml`
- No git commit.

## Changes
Updated `.github/workflows/release.yml` to package desktop release artifacts per platform (matrix preserved: windows/linux/macos).

### Windows (PowerShell)
- Added packaging step `Prepare artifact (Windows)`:
  - builds staging dir `package/${{ matrix.artifact }}/`
  - copies binary as `coreide.exe`
  - includes `LICENSE`, `README.md`
  - creates `${{ matrix.artifact }}.zip` via `Compress-Archive`
  - emits `${{ matrix.artifact }}.zip.sha256` and `checksums.txt` (SHA256)

### Linux (bash)
- Added packaging step `Prepare artifact (Linux)`:
  - stages `coreide` (chmod +x) + `LICENSE` + `README.md`
  - includes `packaging/linux/coreide.desktop` if present; otherwise writes a minimal `.desktop` heredoc in-workflow (safe when `packaging/linux` not yet created)
  - includes `assets/icon.svg` when present
  - creates `${{ matrix.artifact }}.tar.gz`
  - emits `${{ matrix.artifact }}.tar.gz.sha256` and `checksums.txt`

### macOS (bash)
- Added packaging step `Prepare artifact (macOS)`:
  - stages `coreide` (chmod +x) + `LICENSE` + `README.md`
  - creates `${{ matrix.artifact }}.tar.gz`
  - emits `${{ matrix.artifact }}.tar.gz.sha256` and `checksums.txt` (sha256sum/shasum fallback)

### Artifacts / release
- Upload step split by OS to avoid missing-path errors:
  - Windows uploads: `*.zip`, `*.zip.sha256`, `checksums.txt`
  - Linux/macOS uploads: `*.tar.gz`, `*.tar.gz.sha256`, `checksums.txt`
- Release bundle step collects packaged archives (+ android optional) and generates combined `release/checksums.txt` from `*.sha256` (also copies to `release/SHA256SUMS.txt` for compatibility).
- GitHub Release publish (`softprops/action-gh-release@v2`) now publishes packaged files:
  - `release/CoreIDE-windows-x64.zip`
  - `release/CoreIDE-linux-x64.tar.gz`
  - `release/CoreIDE-macos-arm64.tar.gz`
  - `release/CoreIDE-android-debug.apk` (optional)
  - `release/checksums.txt`, `release/SHA256SUMS.txt`, `release/*.sha256`

## Validation
- YAML parse check: `python -c "import yaml; yaml.safe_load(open('.github/workflows/release.yml',encoding='utf-8')); print('YAML OK')"` -> `YAML OK`.

## Notes / risks
- Windows zip is flat (contains `coreide.exe`, `LICENSE`, `README.md` at archive root) per task wording; Linux/macOS tar.gz contains a top-level `${{ matrix.artifact }}/` directory.
- Linux packaging falls back to a minimal inline `.desktop` if `packaging/linux/coreide.desktop` is absent (does not fail build).
- Did not touch other workflow jobs/structure beyond required packaging/release artifact changes.
