# API Rules (PART 13, 14, 15)

⚠️ **These rules are NON-NEGOTIABLE. Violations are bugs.** ⚠️

## CRITICAL - NEVER DO

- Add unversioned API routes outside the listed exceptions
- Add a user-facing route without its page

## CRITICAL - ALWAYS DO

- /api/{api_version}/ routes, OpenAPI and GraphQL in sync
- Compatibility routes keep the target wire format

For complete details, see AI.md PART 13, 14, 15
