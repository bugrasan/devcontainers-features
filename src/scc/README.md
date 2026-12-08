
# scc (scc)

Installs scc (Sloc, Cloc and Code), a fast code counter with complexity estimates, from its official GitHub release. The archive is checked against upstream's checksums.txt.

## Example Usage

```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/scc:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | scc release to install: 'latest' (resolved at build time) or an exact version like '3.5.0' (a leading 'v' is accepted too). See https://github.com/boyter/scc/releases. | string | latest |

## How it works

- Downloads the official [scc](https://github.com/boyter/scc) release archive (`scc_Linux_<arch>.tar.gz`, linux `x86_64`/`arm64`), checks it against the release's `checksums.txt`, and installs the binary as `/usr/local/bin/scc`.
- `version: latest` (the default) downloads from `releases/latest/download/`, so the newest release is picked at **build time**. Pin an exact release (`"3.5.0"` or `"v3.5.0"`) for reproducible builds.
- No language runtime is needed: the release binary is a static Go binary.
- On images without `curl` (for example `debian:latest`), the Feature installs `curl` and `ca-certificates` with apt first.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/bugrasan/devcontainers-features/blob/main/src/scc/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
