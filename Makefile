# PROJECT_NAME and PROJECT_ORG: IDEA.md project variables first (the same source as casgarage), then the git remote, then the directory path (NEVER hardcode)
PROJECT_NAME := $(shell sed -n 's/^project_name:[[:space:]]*//p' IDEA.md 2>/dev/null | head -n1 | tr -d '[:space:]')
ifeq ($(PROJECT_NAME),)
PROJECT_NAME := $(shell git remote get-url origin 2>/dev/null | sed -E 's|.*/([^/]+)$$|\1|; s|\.git$$||' || basename "$$(pwd)")
endif
PROJECT_ORG := $(shell sed -n 's/^project_org:[[:space:]]*//p' IDEA.md 2>/dev/null | head -n1 | tr -d '[:space:]')
ifeq ($(PROJECT_ORG),)
PROJECT_ORG := $(shell git remote get-url origin 2>/dev/null | sed -E 's|.*/([^/]+)/[^/]+(\.git)?$$|\1|' || basename "$$(dirname "$$(pwd)")")
endif

# INTERNAL_NAME: the frozen identity from IDEA.md (internal_name), PROJECT_NAME on first run (PART 0)
INTERNAL_NAME := $(shell sed -n 's/^internal_name:[[:space:]]*//p' IDEA.md 2>/dev/null | head -n1 | tr -d '[:space:]')
ifeq ($(INTERNAL_NAME),)
INTERNAL_NAME := $(PROJECT_NAME)
endif

# Local builds only: VERSION env (user override, AI never sets it) > non-empty release.txt > devel rule (short commit id, "devel" outside git)
VERSION ?= $(shell v=; [ -r release.txt ] && v=$$(tr -d '[:space:]' < release.txt); if [ -n "$$v" ]; then echo "$$v"; else git rev-parse --short=7 HEAD 2>/dev/null || echo devel; fi)

# Build info — BUILD_EPOCH is the single captured time source; BUILD_DATE is
# derived from it (ISO 8601 / RFC 3339 UTC per version_conventions.md)
# Unix build timestamp (seconds, UTC) - used by the updater's devel-channel check
BUILD_EPOCH := $(shell date -u +%s)
# Format: "2025-12-04T13:05:13Z" — derived from BUILD_EPOCH, never captured independently
# Only consumed by the Docker OCI org.opencontainers.image.created label - the app
# no longer embeds BUILD_DATE (it derives build_date() from BUILD_EPOCH at runtime)
BUILD_DATE := $(shell date -u -d @$(BUILD_EPOCH) +"%Y-%m-%dT%H:%M:%SZ")
COMMIT_ID := $(shell git rev-parse --short=7 HEAD 2>/dev/null || echo "N/A")
# COMMIT_ID used directly - no VCS_REF alias

# Official site URL (OPTIONAL - never guess or assume)
# Sources (in order of precedence):
#   1. File: site.txt in project root (single line, URL only)
#   2. Environment variable: OFFICIAL_SITE=<url>
#   3. Empty (no public-site metadata configured)
# NEVER infer from project name, domain, or any other source
OFFICIAL_SITE := $(shell [ -f site.txt ] && head -n 1 site.txt || echo "${OFFICIAL_SITE:-}")

# Rust env vars passed to container for build-info embedding
RUSTFLAGS_EXTRA ?=

# Directories
BINDIR = $(PROJECT_TMP_DIR)/rust/bin
RELDIR = $(PROJECT_TMP_DIR)/rust/release

# Cargo cache bind-mounted from host
# CARGO_CACHE and SCCACHE_CACHE are safe to share across concurrent builds (cargo + sccache use file locking)
# CARGO_TARGET is scoped per project — Cargo target artifacts are not safe to share across projects
TMP_ROOT ?= $(if $(TMPDIR),$(TMPDIR),$(HOME)/.local/tmp)
PROJECT_TMP_DIR ?= $(TMP_ROOT)/$(PROJECT_ORG)/$(INTERNAL_NAME)
CARGO_CACHE   ?= $(PROJECT_TMP_DIR)/rust/cargo
SCCACHE_CACHE ?= $(PROJECT_TMP_DIR)/rust/sccache
CARGO_TARGET  ?= $(PROJECT_TMP_DIR)/rust/target
# Size cap of the Cargo target directory in MB (40 GB): a run that finds it at or over the cap empties it before building
CARGO_TARGET_MAX_MB ?= 40960
# Runs inside the toolchain container, in single-quoted `sh -c` scripts; a double-quoted script spells out the same test with `\$$`
TRIM_CARGO_TARGET = { [ $$(du -sm target | cut -f1) -lt $(CARGO_TARGET_MAX_MB) ] || find target -mindepth 1 -delete; }

# Build targets — space-separated so the shell for-loops iterate per platform (all 7)
PLATFORMS ?= linux/amd64 linux/arm64 darwin/amd64 darwin/arm64 windows/amd64 windows/arm64 freebsd/amd64

# Resource limits — overrideable; prevents any single container from starving concurrent agent builds
# 8g, not 4g or 6g: a full test run is killed (exit 137) at 4g; 6g was the earlier default and left no headroom beside the Go projects' vulnerability scan, so the limit is the same 8g in every template
DOCKER_MEM  ?= 8g
DOCKER_CPUS ?= 2

# CPU weight under contention (Docker's default is 1024): a build never starves the host's other work
DOCKER_CPU_SHARES ?= 256

# Hard ceiling in seconds for ONE container run, so a hung step can never hold a container for hours (raise it for a very long cross-compile)
DOCKER_TIMEOUT ?= 3600


# Docker - Set REGISTRY based on your platform (ghcr.io, registry.gitlab.com, git.example.com)
# The image path is webappsrust/casgarage, lowercased because an OCI repository component must be lowercase (a project named `wordList` publishes `wordlist`)
REGISTRY ?= ghcr.io/$(shell printf '%s' '$(PROJECT_ORG)/$(INTERNAL_NAME)' | tr '[:upper:]' '[:lower:]')
# RUST_DOCKER_RUN: shared docker run prefix (no image) so targets can add mounts before the image
# --rm: never leave an exited container behind; --no-healthcheck: the toolchain image's service HEALTHCHECK must not poll a one-shot build container;
# timeout: a hung run is stopped after DOCKER_TIMEOUT seconds (the signal is forwarded to the container, which stops)
RUST_DOCKER_RUN := timeout -k 30 $(DOCKER_TIMEOUT) docker run --rm --no-healthcheck \
	--name $(PROJECT_NAME)-$$(head -c6 /dev/urandom | od -An -tx1 | tr -d ' \n' | cut -c1-8) \
	--memory=$(DOCKER_MEM) --cpus=$(DOCKER_CPUS) --cpu-shares=$(DOCKER_CPU_SHARES) \
	-v $(PWD):/app \
	-v $(PROJECT_TMP_DIR):$(PROJECT_TMP_DIR) \
	-v $(CARGO_CACHE)/registry:/usr/local/share/cargo/registry \
	-v $(CARGO_CACHE)/git:/usr/local/share/cargo/git \
	-v $(SCCACHE_CACHE):/root/.cache/sccache \
	-v $(CARGO_TARGET):/app/target \
	-w /app \
	-e PROJECT_TMP_DIR=$(PROJECT_TMP_DIR) \
	-e CARGO_HOME=/usr/local/share/cargo \
	-e CARGO_TARGET_DIR=/app/target \
	-e RUSTUP_HOME=/usr/local/share/rustup \
	-e SCCACHE_DIR=/root/.cache/sccache \
	-e VERSION="$(VERSION)" \
	-e COMMIT_ID="$(COMMIT_ID)" \
	-e BUILD_EPOCH="$(BUILD_EPOCH)" \
	-e OFFICIAL_SITE="$(OFFICIAL_SITE)"
RUST_DOCKER := $(RUST_DOCKER_RUN) casjaysdev/rust:latest
# shellcheck and shfmt are in the Go image, not the Rust image: the shell-script gate of `make test` runs there
SHELL_DOCKER := $(RUST_DOCKER_RUN) casjaysdev/go:latest

.DEFAULT_GOAL := help
.PHONY: build release docker test clean help

# =============================================================================
# BUILD - Debug binaries for all platforms (via Docker with cached crates)
# =============================================================================
# Debug build: the dev profile (debug info, no optimization), so a debugger or a backtrace shows real source lines
build: clean
	@mkdir -p $(BINDIR) $(CARGO_CACHE) $(SCCACHE_CACHE) $(CARGO_TARGET)
	@echo "Building debug binaries, version $(VERSION)..."

	# Fetch, local build and every platform in ONE container (one sh -c loop, never a container per platform)
	@$(RUST_DOCKER) sh -c ' \
		set -e; \
		$(TRIM_CARGO_TARGET); \
		echo "Building local binary..."; \
		cargo build --target x86_64-unknown-linux-musl; \
		cp target/x86_64-unknown-linux-musl/debug/$(PROJECT_NAME) $(BINDIR)/$(PROJECT_NAME); \
		if [ -d src/client ]; then cp target/x86_64-unknown-linux-musl/debug/$(PROJECT_NAME)-cli $(BINDIR)/$(PROJECT_NAME)-cli; fi; \
		for platform in $(PLATFORMS); do \
			OS=$${platform%/*}; \
			ARCH=$${platform#*/}; \
			case "$$OS/$$ARCH" in \
				linux/amd64) TARGET="x86_64-unknown-linux-musl" ;; \
				linux/arm64) TARGET="aarch64-unknown-linux-musl" ;; \
				darwin/amd64) TARGET="x86_64-apple-darwin" ;; \
				darwin/arm64) TARGET="aarch64-apple-darwin" ;; \
				windows/amd64) TARGET="x86_64-pc-windows-gnu" ;; \
				windows/arm64) TARGET="aarch64-pc-windows-gnullvm" ;; \
				freebsd/amd64) TARGET="x86_64-unknown-freebsd" ;; \
				*) echo "Unknown platform: $$platform"; exit 1 ;; \
			esac; \
			EXT=""; \
			if [ "$$OS" = "windows" ]; then EXT=".exe"; fi; \
			echo "Building server $$OS/$$ARCH ($$TARGET)..."; \
			rustup target add $$TARGET 2>/dev/null || true; \
			cargo zigbuild --target $$TARGET; \
			cp target/$$TARGET/debug/$(PROJECT_NAME)$$EXT $(BINDIR)/$(PROJECT_NAME)-$$OS-$$ARCH$$EXT; \
			if [ -d src/client ]; then \
				echo "Building CLI $$OS/$$ARCH..."; \
				cargo zigbuild --target $$TARGET --bin $(PROJECT_NAME)-cli; \
				cp target/$$TARGET/debug/$(PROJECT_NAME)-cli$$EXT $(BINDIR)/$(PROJECT_NAME)-cli-$$OS-$$ARCH$$EXT; \
			fi; \
			if [ -d src/agent ]; then \
				echo "Building agent $$OS/$$ARCH..."; \
				cargo zigbuild --target $$TARGET --bin $(PROJECT_NAME)-agent; \
				cp target/$$TARGET/debug/$(PROJECT_NAME)-agent$$EXT $(BINDIR)/$(PROJECT_NAME)-agent-$$OS-$$ARCH$$EXT; \
			fi; \
		done'

	@echo "Build complete: $(BINDIR)/"

# =============================================================================
# RELEASE - Production binaries for all platforms, source archive and checksums
# =============================================================================
# Builds only: it never tags, pushes or publishes (CI/CD tags, builds and publishes the release)
# Production build: the release profile (optimized, stripped, LTO per Cargo.toml), version info embedded
release:
	@mkdir -p $(RELDIR) $(CARGO_CACHE) $(SCCACHE_CACHE) $(CARGO_TARGET)
	@rm -rf $(RELDIR)/*
	@echo "Building production binaries, version $(VERSION)..."

	# Fetch and every platform in ONE container
	@$(RUST_DOCKER) sh -c ' \
		set -e; \
		$(TRIM_CARGO_TARGET); \
		for platform in $(PLATFORMS); do \
			OS=$${platform%/*}; \
			ARCH=$${platform#*/}; \
			case "$$OS/$$ARCH" in \
				linux/amd64) TARGET="x86_64-unknown-linux-musl" ;; \
				linux/arm64) TARGET="aarch64-unknown-linux-musl" ;; \
				darwin/amd64) TARGET="x86_64-apple-darwin" ;; \
				darwin/arm64) TARGET="aarch64-apple-darwin" ;; \
				windows/amd64) TARGET="x86_64-pc-windows-gnu" ;; \
				windows/arm64) TARGET="aarch64-pc-windows-gnullvm" ;; \
				freebsd/amd64) TARGET="x86_64-unknown-freebsd" ;; \
				*) echo "Unknown platform: $$platform"; exit 1 ;; \
			esac; \
			EXT=""; \
			if [ "$$OS" = "windows" ]; then EXT=".exe"; fi; \
			echo "Building server $$OS/$$ARCH ($$TARGET)..."; \
			rustup target add $$TARGET 2>/dev/null || true; \
			cargo --config .cargo/release-paths.toml zigbuild --release --target $$TARGET; \
			cp target/$$TARGET/release/$(PROJECT_NAME)$$EXT $(RELDIR)/$(PROJECT_NAME)-$$OS-$$ARCH$$EXT; \
			if [ -d src/client ]; then \
				echo "Building CLI $$OS/$$ARCH..."; \
				cargo --config .cargo/release-paths.toml zigbuild --release --target $$TARGET --bin $(PROJECT_NAME)-cli; \
				cp target/$$TARGET/release/$(PROJECT_NAME)-cli$$EXT $(RELDIR)/$(PROJECT_NAME)-cli-$$OS-$$ARCH$$EXT; \
			fi; \
			if [ -d src/agent ]; then \
				echo "Building agent $$OS/$$ARCH..."; \
				cargo --config .cargo/release-paths.toml zigbuild --release --target $$TARGET --bin $(PROJECT_NAME)-agent; \
				cp target/$$TARGET/release/$(PROJECT_NAME)-agent$$EXT $(RELDIR)/$(PROJECT_NAME)-agent-$$OS-$$ARCH$$EXT; \
			fi; \
		done'

	# version.txt stays unprefixed (numeric SemVer or the devel commit id)
	@echo "$(VERSION)" > $(RELDIR)/version.txt

	# Source archive (exclude VCS and build artifacts)
	@tar --exclude='.git' --exclude='.github' --exclude='.gitea' \
		--exclude='.claude/settings.local.json' --exclude='.claude/*.lock' --exclude='.claude/backups' --exclude='.claude/cache' --exclude='.claude/history.jsonl' --exclude='.cursor/settings.json' --exclude='.windsurf/settings.json' --exclude='CLAUDE.local.md' --exclude='./volumes' --exclude='.forgejo' --exclude='target' --exclude='binaries' --exclude='releases' --exclude='*.tar.gz' \
		-czf $(RELDIR)/$(PROJECT_NAME)-$(VERSION)-source.tar.gz .

	# Checksums
	@cd $(RELDIR) && FILES="$$(ls)" && sha256sum $$FILES > sha256.txt && sha512sum $$FILES > sha512.txt

	@echo "Release build complete: $(RELDIR)/"

# =============================================================================
# DOCKER - Build container image (no push — pushing is CI/CD's responsibility)
# =============================================================================
# Uses multi-stage Dockerfile - Rust compilation happens inside Docker
# No pre-built binaries needed
docker:
	@echo "Building Docker image $(VERSION)..."

	# Ensure buildx is available
	@docker buildx version > /dev/null 2>&1 || (echo "docker buildx required" && exit 1)

	# Create/use the ONE shared builder (never one per project: every builder is a long-lived buildkit container)
	@docker buildx create --name multiarch-builder --use 2>/dev/null || \
		docker buildx use multiarch-builder

	# Build the local platform and load it into the local image store (no push and no multi-arch: both are CI/CD's responsibility)
	@docker buildx build \
		-f docker/Dockerfile \
		--load \
		--build-arg VERSION="$(VERSION)" \
		--build-arg BUILD_DATE="$(BUILD_DATE)" \
		--build-arg BUILD_EPOCH="$(BUILD_EPOCH)" \
		--build-arg COMMIT_ID="$(COMMIT_ID)" \
		--build-arg OFFICIAL_SITE="$(OFFICIAL_SITE)" \
		-t $(REGISTRY):$(VERSION) \
		-t $(REGISTRY):latest \
		.

	@echo "Docker build complete: $(REGISTRY):$(VERSION)"

# =============================================================================
# TEST - Run all tests with coverage enforcement (via Docker)
# =============================================================================
test:
	@if ls tests/*.sh >/dev/null 2>&1; then $(SHELL_DOCKER) sh -c 'shellcheck tests/*.sh && shfmt -d -i 2 -ci tests/*.sh'; fi
	@echo "Running tests with coverage..."
	@$(RUST_DOCKER) sh -c " \
		{ [ \$$(du -sm target | cut -f1) -lt $(CARGO_TARGET_MAX_MB) ] || find target -mindepth 1 -delete; } && \
		cargo fmt --check && \
		cargo clippy -- -D warnings && \
		cargo audit && \
		cargo deny check advisories && \
		cargo test --no-fail-fast && \
		cargo llvm-cov --summary-only --fail-under-lines 60"
	@echo "Tests complete - Coverage >= 60% required ✓"
	@echo "Running the binary checks (start, --help, --version, CLI)..."
	@./tests/run_tests.sh

# =============================================================================
# CLEAN - Remove build artifacts
# =============================================================================
clean:
	@rm -rf $(BINDIR) $(RELDIR)

# =============================================================================
# HELP - List the targets (the default goal)
# =============================================================================
help:
	@echo "Targets:"
	@echo "  build    Debug binaries for all platforms to $(BINDIR)/"
	@echo "  test     Lint, vulnerability scan, unit tests, then the binary checks (start, --help, --version, CLI)"
	@echo "  release  Production binaries for all platforms, source archive and checksums to $(RELDIR)/"
	@echo "  docker   Container image for the local platform (no push)"
	@echo "  clean    Remove $(BINDIR)/ and $(RELDIR)/"
	@echo "  help     This list"
