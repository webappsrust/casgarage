# CasGarage specification

## Optional parts

- PART 34: REQUIRED
- PART 35: REQUIRED
- PART 36: REQUIRED

## Exception: access key credential store

Overrides AI.md PART 14 "External API Compatibility", the "Credentials" row.

- The S3, S3 Tables, S3 Vectors, Iceberg REST, IAM, STS and Swift compatibility routes, and the file access protocols, authenticate with access key and secret pairs, including temporary credentials.
- This is a credential store of its own, beside the application tokens. It exists because verifying a request signature needs the secret itself, which a hash cannot give.
- Secrets are encrypted at rest with `security.encryption_key` (`enc:v1:`), never stored or logged in clear, and shown once when created.
- Everything else follows the token rules: owner, scope, expiry, revocation, rate limiting and audit.

## Exception: object transfer size and timeouts

Overrides AI.md PART 12 "Request Limits" for routes that upload or download object content, on the S3, Swift, WebDAV, application API and web routes alike.

- `limit.max_body_size` does not apply. A single upload request or multipart part is at most 5 GiB, and an object at most 5 TiB.
- `limit.read_timeout` and `limit.write_timeout` bound the time without transfer progress, not the whole request.
- Authentication, permissions and quotas are checked before the body is read.
- Every other route keeps the AI.md limits.

## App reset

app_reset: true
set_by: specification
