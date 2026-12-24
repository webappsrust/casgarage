# Docker Rules (PART 27)

⚠️ **These rules are NON-NEGOTIABLE. Violations are bugs.** ⚠️

## CRITICAL - NEVER DO

- Put a Dockerfile or compose file in the root
- Add Dockerfile.build without a real need
- Use LABEL blocks

## CRITICAL - ALWAYS DO

- Multi-stage build, alpine runtime, tini
- Keep the image contract packages

For complete details, see AI.md PART 27
