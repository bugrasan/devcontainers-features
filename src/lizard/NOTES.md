## How it works

- Runs `uv tool install lizard` (or `lizard==<version>`) as the **remote user**, so `lizard` lands in `~/.local/bin`. **`~/.local/bin` must be on `PATH`.**
- Needs uv and Python already in place: add the `python` Feature and the `uv` Feature (`ghcr.io/bugrasan/devcontainers-features/uv`) before this one. The build fails with a clear error when uv is missing.
- Uses the Python that uv finds first; this Feature sets no uv settings.
- Cleans uv's cache after the install.
