# Backend Rules (PART 9, 10, 11, 32)

⚠️ **These rules are NON-NEGOTIABLE. Violations are bugs.** ⚠️

## CRITICAL - NEVER DO

- Build SQL from strings
- Log secrets or tokens
- Send user-supplied destinations through Tor

## CRITICAL - ALWAYS DO

- Argon2id for passwords, SHA-256 for tokens
- Canonical error envelope
- Access key secrets follow the SPEC.md exception

For complete details, see AI.md PART 9, 10, 11, 32
