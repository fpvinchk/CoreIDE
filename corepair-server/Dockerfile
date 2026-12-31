# syntax=docker/dockerfile:1

# ---- builder ----
FROM rust:1-slim-bookworm AS builder

WORKDIR /app

# Copy manifests first for better layer caching when source changes.
COPY Cargo.toml Cargo.lock ./
COPY src ./src
COPY static ./static

# reqwest uses rustls-tls (no OpenSSL); no extra system libs required.
RUN cargo build --release --locked

# ---- runtime ----
FROM debian:bookworm-slim AS runtime

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=builder /app/target/release/corepair-server /usr/local/bin/corepair-server

# Run as non-root.
RUN useradd -r -u 10001 -s /usr/sbin/nologin corepair
USER corepair

ENV COREPAIR_PORT=8787 \
    RUST_LOG=info

EXPOSE 8787

CMD ["corepair-server"]
