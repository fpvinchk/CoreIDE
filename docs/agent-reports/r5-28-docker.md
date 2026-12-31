# r5-28 — Docker packaging (corepair-server)

## Created
- `corepair-server/Dockerfile`
- `corepair-server/.dockerignore`
- `corepair-server/docker-compose.yml`

## Decisions
- **Multi-stage build**: `rust:1-slim-bookworm` builder (`cargo build --release --locked`), runtime `debian:bookworm-slim`.
- **Runtime deps**: only `ca-certificates` (for HTTPS, e.g. Supabase). No OpenSSL/libssl needed: `reqwest` uses `rustls-tls`; server binds plain HTTP on `0.0.0.0:8787`.
- **Static UI**: `static/mobile.html` is embedded at compile time via `include_str!` (`src/routes/mobile.rs`), so no static files needed in runtime image.
- **Storage/volumes**: none. Server state is fully in-memory (`src/state.rs`, `RwLock` over HashMaps for users/sessions/pairing codes/agents; explicit in-memory safety limits). No file/DB persistence; state resets on restart (MVP by design). This is documented in `docker-compose.yml`.
- **Security defaults in compose**: `read_only: true`, `tmpfs: /tmp`, `no-new-privileges`, non-root user in image (`corepair`, uid 10001).
- **Secrets**: none baked in. Supabase/CORS env vars are commented placeholders in compose.

## Run
```bash
cd corepair-server
docker compose up --build
# health: http://localhost:8787/health
```

## Validation
- `docker-compose.yml` YAML parsed OK (`python yaml.safe_load`); `docker compose config` not runnable in this env (docker CLI not installed).
- `git commit` not performed (per task rule).
