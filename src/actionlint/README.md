
# actionlint (actionlint)

Installs actionlint, a static checker for GitHub Actions workflow files, from its official GitHub release. The archive is checked against upstream's checksums file.

## Example Usage

```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/actionlint:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | actionlint release to install: 'latest' (resolved at build time) or an exact version like '1.7.11' (a leading 'v' is accepted too). See https://github.com/rhysd/actionlint/releases. | string | latest |

## How it works

- Downloads the official [actionlint](https://github.com/rhysd/actionlint) release archive (`actionlint_<version>_linux_<arch>.tar.gz`, linux `amd64`/`arm64`), checks it against the release's `actionlint_<version>_checksums.txt`, and installs the binary as `/usr/local/bin/actionlint`.
- `version: latest` (the default) is resolved at **build time** by following the `releases/latest` redirect, with the GitHub API as a fallback. Pin an exact release (`"1.7.11"` or `"v1.7.11"`) for reproducible builds.
- No language runtime is needed: the release binary is a static Go binary.
- actionlint checks `run:` scripts with `shellcheck` and Python scripts with `pyflakes` when they are on `PATH`. This Feature installs neither.
- On images without `curl` (for example `debian:latest`), the Feature installs `curl` and `ca-certificates` with apt first.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/bugrasan/devcontainers-features/blob/main/src/actionlint/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
