# CasGarage

Self-hosted, S3-compatible object storage server with an
administrative web interface, shipped as one self-contained program.
Written in Rust, MIT licensed.

## Status

Early development. The code is a scaffold: the storage engine, the S3
API and most of the web interface are not implemented yet, so there is
no release to install. Remaining work is listed in
[TODO.AI.md](TODO.AI.md).

## Planned features

See [IDEA.md](IDEA.md) for the product definition: buckets and objects,
access keys, a distributed storage engine, S3, S3 Tables, S3 Vectors,
Iceberg REST and Swift APIs, file access protocols, accounts,
organizations and custom domains.

## Configuration

Configuration is generated on first run and managed from the web
interface. Nothing needs to be written by hand.

## Development

All builds and tests run in containers through `make`:

| Target | Purpose |
|---|---|
| `make build` | Debug binaries |
| `make test` | Lint, tests and coverage |
| `make release` | Release binaries and checksums |
| `make docker` | Container image |
| `make clean` | Remove build output |

The specification is [AI.md](AI.md), with project overrides in
[SPEC.md](SPEC.md). Contributions: see
[.github/CONTRIBUTING.md](.github/CONTRIBUTING.md).

## License

MIT, see [LICENSE.md](LICENSE.md).
