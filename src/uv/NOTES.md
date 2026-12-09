## How it works

- Runs upstream's official installer (`https://astral.sh/uv/install.sh`, or `https://astral.sh/uv/<version>/install.sh` for a pinned version) as the **remote user**, so `uv` and `uvx` land in `~/.local/bin`. Nothing is installed system wide.
- Sets `UV_NO_MODIFY_PATH=1`, so the installer leaves the shell rc files alone. **`~/.local/bin` must already be on `PATH`**, for example with `ENV PATH="/home/<user>/.local/bin:${PATH}"` in the image's Dockerfile.
- Fails when the remote user is root: uv would land in `/root`, out of reach of every other user. Set `remoteUser` to a non-root user.
- Adds no checks of its own: download and verification are the official installer's job.
- Installs after the `python` Feature, so Features that run `uv tool install` (for example `lizard` and `speckit`) find both uv and Python.
- The build needs `astral.sh` and `releases.astral.sh`.
