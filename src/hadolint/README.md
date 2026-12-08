
# hadolint (hadolint)

Installs hadolint, a Dockerfile linter, as upstream's statically linked binary from its official GitHub release (no Haskell toolchain). The binary is checked against upstream's sha256 checksums.

## Example Usage

```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/hadolint:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | hadolint release to install: 'latest' (resolved at build time) or an exact version like '2.14.0' (a leading 'v' is accepted too). Supports 2.13.0 and later. See https://github.com/hadolint/hadolint/releases. | string | latest |

## How it works

- Downloads the official [hadolint](https://github.com/hadolint/hadolint) release binary (`hadolint-linux-<arch>`, linux `x86_64`/`arm64`), checks its sha256, and installs it as `/usr/local/bin/hadolint`.
- The release binary is statically linked, so the image needs no Haskell toolchain or runtime. It is large (about 56 MB for 2.15.1 on x86_64) because the Haskell runtime and ShellCheck are compiled into it.
- `version: latest` (the default) downloads from `releases/latest/download/`, so the newest release is picked at **build time**. Pin an exact release (`"2.14.0"` or `"v2.14.0"`) for reproducible builds.
- Supported versions: 2.13.0 and later. Older releases name their assets `hadolint-Linux-<arch>`.
- Checksums: releases since 2.15.0 ship one `checksums.sha256`; older ones ship `<asset>.sha256`. The Feature tries the first and falls back to the second.
- On images without `curl` (for example `debian:latest`), the Feature installs `curl` and `ca-certificates` with apt first.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/bugrasan/devcontainers-features/blob/main/src/hadolint/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
