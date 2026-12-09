
# speckit (speckit)

Installs GitHub Spec Kit's 'specify' CLI (Spec-Driven Development) via uv. Requires Python 3.11+ and uv to already be present.

## Example Usage

```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/speckit:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | spec-kit release to install: 'latest' (newest release tag, resolved at build time) or an exact release tag like '0.12.11'. | string | latest |

## Prerequisites

This Feature installs the `specify` CLI with `uv tool install` and does **not**
install its runtime dependencies. Both must already be present:

- **uv** — used to install (and self-upgrade) the CLI.
- **Python 3.11+** — required by spec-kit.

On the pre-baked `devcontainer-base-ai` image both are already provided (uv from
the `uv` Feature, Python from the `python` Feature). On other images make sure uv
and Python 3.11+ are on `PATH` first: Python via the `python` Feature, and uv
via this repo's `uv` Feature (`ghcr.io/bugrasan/devcontainers-features/uv`) or
your base image.

```json
"features": {
    "ghcr.io/devcontainers/features/python:1": { "version": "3.12" },
    "ghcr.io/bugrasan/devcontainers-features/uv:1": {},
    "ghcr.io/bugrasan/devcontainers-features/speckit:1": {}
}
```

The binary is installed under the remote user's `~/.local/bin` and symlinked to
`/usr/local/bin/specify`, so `specify` is on `PATH` for every shell.

Python and uv stay ordering-only (`installsAfter`), not `dependsOn`: the `uv`
Feature refuses a root remote user, so a dependency would break this Feature on
root images that already ship uv.

## Auto-update (opt-in, currently disabled)

A copilot-cli-style startup self-upgrade is included but **commented out** in
both `install.sh` and `devcontainer-feature.json`. When enabled, installing with
`version: latest` writes `/etc/devcontainer-speckit/auto-update`, and a
`postStartCommand` runs `specify self upgrade` on each container start (which,
for a `uv tool` install, re-fetches the newest release even from a pinned tag).
Enable it by uncommenting both halves.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/bugrasan/devcontainers-features/blob/main/src/speckit/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
