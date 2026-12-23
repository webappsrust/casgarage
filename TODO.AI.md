# TODO

- [ ] Write SPEC.md for what AI.md has no contract for: the storage engine (on-disk format, placement, replication, erasure coding, consistency, repair), the S3 family and Swift APIs, the file access protocols, access key secret storage.
- [ ] Verify the RFC set in IDEA.md is closed as AI.md "RFC-Based Applications" requires (every updating RFC and normative reference), then add one test or non-goal row per MUST.
- [ ] Activate multi-user accounts in SPEC.md (IDEA.md describes a User role; AI.md PART 34 needs SPEC.md to enable it).
- [ ] Before building the MinIO and Garage data directory import, record how their formats are learned without using AGPL source.
- [ ] Remove Garage from README.md, docs/, Cargo.toml comments and `src/garage/`, which still describe an embedded or forked Garage engine.
- [ ] Finish reading AI.md and checking IDEA.md against it: lines 1-16448 (preamble, PART 0-8) are read; resume at PART 9, line 16449. Write SPEC.md only after the last PART.
- [ ] IDEA.md: reword bucket quotas and per-key rate limits as operator resource caps, 0 = unlimited (AI.md "Licensing & Features").
- [ ] IDEA.md: describe organizations and custom domains, add their routes, and drop "multi-tenancy" from later releases; SPEC.md activates PART 34, 35 and 36.
- [ ] IDEA.md: list every project config key and secret key with default and meaning (AI.md PART 5 "Configuration Key Reference").
- [ ] IDEA.md: pair every user-facing API route with a page (AI.md PART 1, pairing rule).
- [ ] IDEA.md: state plain FTP and unencrypted NFS as labeled, off-by-default security tradeoffs; remove restated AI.md rules (the cluster mirror sentence).
- [ ] SPEC.md: object and file protocol traffic cannot use the default limits (10 writes and 10 uploads per window, 10MB body, 30s read and write timeouts).
- [ ] SPEC.md: access key secrets must be recoverable to verify S3 signatures, unlike hashed tokens.
- [ ] Rename LICENSE to LICENSE.md (AI.md PART 2).
- [ ] SPEC.md: S3 and Swift clients authenticate their own way; AI.md PART 8 allows this only on compatibility-layer routes, so declare those routes as such. File protocol logins need the same token mapping.
- [ ] IDEA.md: name the config keys of each raw listener (`ftp.plain.*`, `ftp.tls.*`, `sftp.*`, `nfs.*`, passive port range) with defaults, per AI.md "Raw Protocol Ports".
