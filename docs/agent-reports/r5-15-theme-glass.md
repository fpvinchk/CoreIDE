# r5-15 theme glass

## Scope
- `src/theme.rs` only.

## Changes
- Added explicit frosted/liquid-glass tokens to `MaterialTheme`:
  - `surface_glass: Color32` (semi-transparent frosted base surface, alpha).
  - `overlay_glass: Color32` (semi-transparent frosted overlay/modal surface, alpha).
  - Verified existing `glass_shadow` (soft translucent shadow) and `glass_sheen_top`/`glass_sheen_bottom` (sheen gradient endpoints) are present and used.
- Initialized new tokens in `from_seed` for both dark/light themes with balanced alpha/tint values.
- Added unit test `frosted_surface_glass_tokens_are_translucent_and_layered` (translucency, layering, soft dark shadow, sheen gradient presence, AA readability on composited `surface_glass`).
- No new helper functions added (no confirmed `main.rs` usage; avoided dead code).

## Validation
- `rustfmt --edition 2021 --check src/theme.rs` — clean.
- `cargo test` (bin) — theme tests: **12 passed, 0 failed** (includes existing 11 + new 1).
- `cargo check` — fails on pre-existing unrelated `src/main.rs` syntax error (`unexpected closing delimiter` around `impl LineEnding`, unmodified by this task; workspace has other unrelated dirty files).

## Notes
- Did not touch `main.rs` / did not `git commit` (per instructions).
