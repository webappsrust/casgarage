# =============================================================================
# Build Stage - Compile Rust binary
# =============================================================================
# Build natively and cross-compile: an emulated builder cannot link proc-macros
FROM --platform=$BUILDPLATFORM casjaysdev/rust:latest AS builder

# Install git and bash (git: required for cargo fetch; bash: for build scripts)
RUN apk add --no-cache git bash

ARG TARGETARCH
ARG VERSION=devel
ARG BUILD_DATE
ARG BUILD_EPOCH
ARG COMMIT_ID
ARG OFFICIAL_SITE

WORKDIR /app

# Copy manifests first for layer caching
COPY Cargo.toml Cargo.lock ./

# Create a stub src/main.rs so cargo can resolve deps without full source
RUN mkdir src && echo 'fn main() {}' > src/main.rs && \
    cargo fetch --locked

# Copy full source and build
# NOTE: SAML is off by default (no --features saml) so it is compiled out
# entirely unless a project needs it. The `saml` crate (danielkov/saml) is
# pure Rust with no C-library dependency, so a --features saml build is
# STILL the same fully-static musl artifact as the default build — no
# additional toolchain packages or dynamic linking are required either way
# (see PART 3 § SAML crate maturity note for the v0.0.1-alpha caveat).
COPY . .
RUN VERSION="${VERSION}" \
    COMMIT_ID="${COMMIT_ID}" \
    BUILD_EPOCH="${BUILD_EPOCH}" \
    OFFICIAL_SITE="${OFFICIAL_SITE}" \
    cargo --config .cargo/release-paths.toml zigbuild --release --locked \
    --target "$([ "$TARGETARCH" = "arm64" ] && echo "aarch64-unknown-linux-musl" || echo "x86_64-unknown-linux-musl")" && \
    mkdir -p /app/binary && cp target/*/release/casgarage /app/binary/casgarage

# =============================================================================
# Runtime Stage - Minimal Alpine image
# =============================================================================
FROM alpine:latest

# ARGs for build-time values (set by docker build --build-arg)
ARG VERSION=devel
ARG BUILD_DATE
ARG BUILD_EPOCH
ARG COMMIT_ID
ARG LICENSE=MIT

# No LABEL blocks — all image metadata is applied as OCI annotations at build time.
# Pass --annotation flags to docker buildx build (or use docker/metadata-action
# annotations: output in GitHub Actions). Annotations attach to the manifest index
# and are visible on multiarch pulls. LABEL applies only to per-platform layers.
# See dockerfile_conventions.md → OCI Annotations.

# Install required packages
# NOTE: Tor binary installed but NOT configured here - binary handles all Tor setup (see PART 32)
# NOTE: A SAML-enabled build (--features saml) is pure Rust and statically
# linked, same as the default build — no additional runtime packages needed.
RUN apk add --no-cache \
    git \
    curl \
    bash \
    tini \
    tor \
    i2pd \
    tzdata \
    ca-certificates

# NO directory creation - binary handles ALL setup based on env vars
# This allows users to override CONFIG_DIR, DATA_DIR, etc.
# Docker volume mounts auto-create mount points

# Copy binary from builder stage (multi-stage build)
COPY --from=builder /app/binary/casgarage /usr/local/bin/casgarage

# Copy BUILD-TIME overlay (entrypoint.sh) from docker/rootfs/ into image
# Note: This is docker/rootfs/ (build context), NOT runtime ./volumes/ mounts
COPY docker/rootfs/ /

# Copy Dockerfile to image (for reference and backup)
COPY docker/Dockerfile /root/Dockerfile

# Make all binaries/scripts in /usr/local/bin executable (755)
RUN chmod 755 /usr/local/bin/*

# Set environment
# Note: Tor available (binary installed) but server binary controls Tor startup (see PART 32)
# DATABASE_DIR is set below in every image (the canonical SQLite location); the AIO entrypoint additionally sets the separate DB_* settings (DB_TYPE=postgres, DB_HOST as the PostgreSQL socket, DB_NAME, DB_USER, DB_PASSWORD) after initializing PostgreSQL, and that database then takes precedence over the SQLite files.
# MODE is never baked into the image — binary defaults to production; dev/test compose set MODE explicitly (production compose sets neither)
ENV TZ=America/New_York \
    DATABASE_DIR=/data/db/sqlite

# Expose internal port (always 80)
EXPOSE 80

# Stop signal for graceful shutdown
STOPSIGNAL SIGRTMIN+3

# Health check (long start period for services that need initialization)
HEALTHCHECK --start-period=10m --interval=5m --timeout=15s --retries=3 \
    CMD /usr/local/bin/casgarage --status || exit 1

# Use tini as init with signal propagation
# -p SIGTERM: propagate SIGTERM to child processes
ENTRYPOINT [ "tini", "-p", "SIGTERM", "--", "/usr/local/bin/entrypoint.sh" ]
