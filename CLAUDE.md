# CasGarage

Self-hosted S3-compatible object storage server in Rust.

Project `casgarage`, organization `webappsrust`.

## Read first

1. `IDEA.md`: what the product does.
2. `SPEC.md`: project overrides. Wins over `AI.md`.
3. `AI.md`: how it is built. Read-only, very large: find the PART in
   its index and read only that slice.
4. `TODO.AI.md`: remaining work.

Order of authority: `SPEC.md`, `AI.md`, then global configuration.

## Before ANY code change

- Read the matching `.claude/rules/` file and the PART it names.
- Inventory the whole topic (terms, file names, limits) across code,
  tests, docs, config and rule files; change every place, grep again.
- Never guess. Ask.

## Always

- Build and test only in containers, through `make`.
- Server-rendered pages that work without JavaScript.
- Keep `IDEA.md`, docs and API descriptions in step with the code.

## Never

- Edit `AI.md`, or add a `SPEC.md` override nobody approved.
- Leave stubs or TODO comments in code.
- Add client-side rendering, external schedulers or paid tiers.
- Add files to the root that `AI.md` PART 3 does not list.

## Rules

`.claude/rules/`: ai, project, config, binary, backend, api, frontend,
features, service, makefile, docker, cicd, testing, optional.
