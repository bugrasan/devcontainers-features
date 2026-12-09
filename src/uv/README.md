
# uv (uv)

Installs uv, the Python package and project manager, with upstream's official installer, for the remote user only (~/.local/bin). Needs a non-root remote user and ~/.local/bin on PATH.

## Example Usage

```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/uv:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | uv release to install: 'latest' or an exact version like '0.9.0' (a leading 'v' is accepted too). See https://github.com/astral-sh/uv/releases. | string | latest |

## How it works

- Runs upstream's official installer (`https://astral.sh/uv/install.sh`, or `https://astral.sh/uv/<version>/install.sh` for a pinned version) as the **remote user**, so `uv` and `uvx` land in `~/.local/bin`. Nothing is installed system wide.
- Sets `UV_NO_MODIFY_PATH=1`, so the installer leaves the shell rc files alone. **`~/.local/bin` must already be on `PATH`**, for example with `ENV PATH="/home/<user>/.local/bin:${PATH}"` in the image's Dockerfile.
- Fails when the remote user is root: uv would land in `/root`, out of reach of every other user. Set `remoteUser` to a non-root user.
- Adds no checks of its own: the official installer verifies the uv archive against the sha256 embedded in the installer for that release.
- Sets `UV_INSTALL_DIR=~/.local/bin` for the installer run only, so `XDG_*` settings in the build environment can't move uv elsewhere.
- Installs after the `python` Feature, so Features that run `uv tool install` (for example `lizard` and `speckit`) find both uv and Python.
- The build needs `astral.sh` and `releases.astral.sh`.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/bugrasan/devcontainers-features/blob/main/src/uv/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
