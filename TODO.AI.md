# TODO

- [ ] Decide the storage engine: the old plan forks or embeds Garage, which is AGPL-3.0, while this project is MIT. Check AI.md PART 2 and record the decision in SPEC.md.
- [ ] Write SPEC.md for what AI.md has no contract for: S3 operations (including signed `GET /` versus the homepage, and root-level `/{bucket}` paths), cluster replication, access key secret storage.
- [ ] Activate multi-user accounts in SPEC.md (IDEA.md describes a User role; AI.md PART 34 needs SPEC.md to enable it).
