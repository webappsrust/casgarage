# Contributing to CasGarage

## Reporting problems

Search the [issues](https://github.com/webappsrust/casgarage/issues)
first. A new report states the steps to reproduce, the expected and
actual behavior, the version and the platform. Report security
problems privately to the maintainer, never in a public issue.

## Changes

- [IDEA.md](../IDEA.md) says what the product does.
- [AI.md](../AI.md) says how it is built; [SPEC.md](../SPEC.md) holds
  the project overrides.
- Build and test with `make build` and `make test`; both run in
  containers, so no local Rust toolchain is needed.
- New behavior comes with tests. Keep documentation in step with code.

## License

Contributions are accepted under the MIT License.
