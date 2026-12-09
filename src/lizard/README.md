
# lizard (lizard)

Installs lizard, a code complexity analyzer, as a uv tool for the remote user (~/.local/bin). Requires uv and Python to already be present.

## Example Usage

```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/lizard:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | lizard release to install from PyPI: 'latest' or an exact version like '1.17.31' (a leading 'v' is accepted too). See https://pypi.org/project/lizard/. | string | latest |

## How it works

- Runs `uv tool install lizard` (or `lizard==<version>`) as the **remote user**, so `lizard` lands in `~/.local/bin`, unless uv's own settings (`UV_TOOL_BIN_DIR`) point elsewhere. **That directory must be on `PATH`.**
- Needs uv and Python already in place: add the `python` Feature and the `uv` Feature (`ghcr.io/bugrasan/devcontainers-features/uv`) before this one. The build fails with a clear error when uv is missing.
- Uses the Python that uv finds first; this Feature sets no uv settings.
- Cleans uv's cache after the install.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/bugrasan/devcontainers-features/blob/main/src/lizard/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
