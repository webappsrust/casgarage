# TODO

Order: IDEA.md, then SPEC.md, then code. The code in `src/` is an early
scaffold that predates the current IDEA.md (many modules are stubs).

## IDEA.md

- [ ] IDEA.md: reword bucket quotas and per-key rate limits as operator resource caps, 0 = unlimited (AI.md "Licensing & Features").
- [ ] IDEA.md: list every project config key and secret key with default and meaning (AI.md PART 5 "Configuration Key Reference").
- [ ] IDEA.md: pair every user-facing API route with a page (AI.md PART 1, pairing rule).
- [ ] IDEA.md: state plain FTP and unencrypted NFS as labeled, off-by-default security tradeoffs; remove restated AI.md rules (the cluster mirror sentence).
- [ ] IDEA.md: declare the S3 family and Swift routes as compatibility-layer routes (AI.md PART 8 allows other client authentication only there).
- [ ] IDEA.md: name the config keys of each raw listener (`ftp.plain.*`, `ftp.tls.*`, `sftp.*`, `nfs.*`, passive port range) with defaults, per AI.md "Raw Protocol Ports".
- [ ] IDEA.md: rewrite the API and page route tables with separate `Path` and `Method` columns, one backticked path per row; page routes also need `Form fields` and `Paired API route`, API routes a `GraphQL field` column (AI.md PART 14 "Template route inventory").
- [ ] IDEA.md: give S3, S3 Tables, S3 Vectors, Iceberg, IAM/STS and Swift compatibility one row per target route marked implemented or not supported, plus the collision table (AI.md PART 14 "External API Compatibility").
- [ ] IDEA.md and SPEC.md: say how object data is protected; AI.md PART 22 backups leave `{data_dir}` out unless `--include-data` is given, with fixed restore size limits.
- [ ] IDEA.md: give every project page and action a full contract (form fields, paired API route, authorization, response, audit event) and state the purpose of each project admin section (AI.md PART 17).
- [ ] IDEA.md: declare the `casgarage-cli` project commands and flags (AI.md PART 33 "Project-Specific Commands").
- [ ] IDEA.md: the built-in `user` role only reads (AI.md PART 34 "User Roles & Permissions"); define which role or route override lets a user create and delete buckets, objects and access keys, and add the `Permission` route column.
- [ ] IDEA.md: declare a transfer rate limit class (`limit.{class}.requests` and `.window`, with defaults) for object traffic (AI.md PART 12 "Machine-only transfer routes").

## SPEC.md and design

- [ ] Add to SPEC.md contracts for what AI.md has no contract for: the storage engine (on-disk format, placement, replication, erasure coding, consistency, repair, keeping the data of an automatically pruned node until the IDEA.md repair delay passes), the S3 family and Swift APIs, the file access protocols, custom domain to bucket mapping.
- [ ] Verify the RFC set in IDEA.md is closed as AI.md "RFC-Based Applications" requires (every updating RFC and normative reference), then add one test or non-goal row per MUST.
- [ ] Before building the MinIO and Garage data directory import, record how their formats are learned without using AGPL source.
- [ ] SPEC.md: register buckets and objects in the data ownership registry so account export and deletion cover them (AI.md PART 11 "Data Request Lifecycle").
- [ ] Add to SPEC.md contracts for organization-owned resources under `/api/{api_version}/orgs/{slug}/...` (AI.md PART 34 "Organization-owned project resources").

## Code and repository

- [ ] Replace the Garage scaffold: remove `src/garage/` and Garage mentions in README.md, docs/, CONTRIBUTING.md, Cargo.toml, Makefile, Dockerfiles and Jenkinsfile.
- [ ] Fix repository metadata: `casapps` URLs (Cargo.toml, docker/, Jenkinsfile, scripts/, frontend template) to `webappsrust`.
- [ ] Rename LICENSE to LICENSE.md with third-party licenses; delete IMPLEMENTATION_STATUS.md (status report file).
- [ ] Create CLAUDE.md, AGENTS.md and `.claude/rules/` (AI.md PART 0).
- [ ] Makefile (PART 26): only build, test, release, docker, clean, help; no cargo on the host; release never publishes.
- [ ] Docker (PART 27): move root Dockerfile, Dockerfile.dev and docker-compose.yml into `docker/` in the required form; remove `k8s/` unless IDEA.md needs it.
- [ ] Add the CI/CD workflows for all five providers (PART 28); `.github/` has no files.
- [ ] Replace the Leptos client-side `frontend/` with server-rendered Askama pages that work without JavaScript (PART 16).
- [ ] Check dependencies against the approved list and license rules (jsonwebtoken, bcrypt, chrono, rusqlite) (PART 5).
- [ ] Core server: paths, configuration, CLI flags, errors, database (PART 4-10).
- [ ] Security, logging, server settings, health, API, TLS (PART 11-15).
- [ ] Web UI, admin panel, email, scheduler, GeoIP, metrics, backup, update, service (PART 16-25).
- [ ] Accounts, organizations, custom domains (PART 34-36).
- [ ] Storage engine, S3 family, Swift and file protocols (needs the SPEC.md contracts).
- [ ] `casgarage-cli` client (PART 33), i18n and a11y (PART 31), Tor and I2P (PART 32).
- [ ] Unit tests and `tests/` scripts replacing the stubs (PART 29); docs/ pages (PART 30); README.md.
