# TODO

- [ ] Write SPEC.md for what AI.md has no contract for: the storage engine (on-disk format, placement, replication, erasure coding, consistency, repair), the S3 family and Swift APIs, the file access protocols, access key secret storage.
- [ ] SPEC.md: signed `GET /` (ListBuckets) shares an address with the homepage, and AI.md "Collisions" gives it to the frontend; record the exception.
- [ ] Verify the RFC set in IDEA.md is closed as AI.md "RFC-Based Applications" requires (every updating RFC and normative reference), then add one test or non-goal row per MUST.
- [ ] Activate multi-user accounts in SPEC.md (IDEA.md describes a User role; AI.md PART 34 needs SPEC.md to enable it).
- [ ] Before building the MinIO and Garage data directory import, record how their formats are learned without using AGPL source.
- [ ] Remove Garage from README.md, docs/, Cargo.toml comments and `src/garage/`, which still describe an embedded or forked Garage engine.
