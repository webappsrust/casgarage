# Makefile Rules (PART 26)

⚠️ **These rules are NON-NEGOTIABLE. Violations are bugs.** ⚠️

## CRITICAL - NEVER DO

- Add targets beyond build, test, release, docker, clean, help
- Run cargo on the local machine
- Publish from make release
- Use make in CI

## CRITICAL - ALWAYS DO

- Run toolchains in casjaysdev/rust:latest
- Keep caches and output outside the checkout

For complete details, see AI.md PART 26
