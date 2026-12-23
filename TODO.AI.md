# TODO

- [ ] Write SPEC.md for what AI.md has no contract for: the storage engine (on-disk format, placement, replication, erasure coding, consistency, repair), S3 operations, access key secret storage.
- [ ] Decide in SPEC.md where the S3 service listens: signed `GET /` and root-level `/{bucket}` paths share the address of the web interface.
- [ ] Decide how multi-site survival works with AI.md cluster mode, which needs one shared PostgreSQL/MySQL/MSSQL database plus Valkey/Redis: losing that site stops the cluster.
- [ ] Activate multi-user accounts in SPEC.md (IDEA.md describes a User role; AI.md PART 34 needs SPEC.md to enable it).
- [ ] Remove Garage from README.md, docs/, Cargo.toml comments and `src/garage/`, which still describe an embedded or forked Garage engine.
