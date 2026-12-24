# Configuration Rules (PART 5, 6, 12)

⚠️ **These rules are NON-NEGOTIABLE. Violations are bugs.** ⚠️

## CRITICAL - NEVER DO

- Require a config file for first run
- Use .env files
- Parse booleans with str::parse

## CRITICAL - ALWAYS DO

- Generate server.yml with defaults at runtime
- Secrets go in secrets.yml
- Object routes follow the SPEC.md limit exception

For complete details, see AI.md PART 5, 6, 12
