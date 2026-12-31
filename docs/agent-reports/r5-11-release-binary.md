# r5-11 — release.yml binary name fix

## Problem
- `Cargo.toml` package name: `coreide` (no `[[bin]]` override) → cargo produces `coreide` / `coreide.exe`.
- `.github/workflows/release.yml` matrix used `binary: CoreIDE` / `CoreIDE.exe`.
- Packaging steps resolved source as `target/${{ matrix.target }}/release/${{ matrix.binary }}` and failed with "Binary not found" on Linux/macOS (case-sensitive).

## Fix
- Changed matrix `binary` values to actual produced names:
  - `windows/x64`: `coreide.exe`
  - `linux/x64`: `coreide`
  - `macos/arm64`: `coreide`

## Verification
- Grepped all `binary` / `matrix.binary` references in `.github/workflows/release.yml`:
  - 3 matrix definitions (lines 34/40/46) now `coreide.exe` / `coreide` / `coreide`.
  - 3 usages (lines 88/108/144) remain `target/${{ matrix.target }}/release/${{ matrix.binary }}` and now resolve to real files.
- Packaging destinations already matched (`coreide.exe` on Windows, `coreide` on Linux/macOS); no other name mismatches.
- YAML parse: `python -c "import yaml; yaml.safe_load(open(...))"` → `YAML OK`.

## Files changed
- `.github/workflows/release.yml` (3 replacements, matrix binary names only)
