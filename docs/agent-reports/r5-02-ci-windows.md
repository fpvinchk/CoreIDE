# r5-02 — CI: Windows matrix

## Scope
- Touched only: `.github/workflows/ci.yml` (+ this report).

## Changes
- `check`: added matrix `os: [ubuntu-latest, windows-latest]` (`fail-fast: false`), `runs-on: ${{ matrix.os }}`.
- `test`: added same matrix (`os: [ubuntu-latest, windows-latest]`), `runs-on: ${{ matrix.os }}`.
- `check` / `test`: gated `Install Linux dependencies` step with `if: runner.os == 'Linux'` (skipped on Windows).
- `fmt`: left ubuntu-only (no matrix).
- `clippy`: left ubuntu-only (no matrix); Linux deps step unchanged.
- `repo-sanity`: left ubuntu-only (secret scan / UTF-8 / no-binaries / packaging-assets / HTML smoke unchanged).
- `Swatinem/rust-cache@v2`: kept in `check` and `test` (works on Windows).

## Validation
- `python -c "import yaml; yaml.safe_load(open('.github/workflows/ci.yml', encoding='utf-8')); print('YAML OK')"` → `YAML OK`.
- Structural check confirms only `check` and `test` gained matrix + Linux-only guard; other jobs unchanged.

## Notes / risks
- Windows runners default to `pwsh` for unlabeled `run:` steps; existing `cargo` commands are shell-agnostic. Linux-only apt step is explicitly guarded.
- No git commit made (per instructions).
