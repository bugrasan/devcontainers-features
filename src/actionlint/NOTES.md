## How it works

- Downloads the official [actionlint](https://github.com/rhysd/actionlint) release archive (`actionlint_<version>_linux_<arch>.tar.gz`, linux `amd64`/`arm64`), checks it against the release's `actionlint_<version>_checksums.txt`, and installs the binary as `/usr/local/bin/actionlint`.
- `version: latest` (the default) is resolved at **build time** by following the `releases/latest` redirect, with the GitHub API as a fallback. Pin an exact release (`"1.7.11"` or `"v1.7.11"`) for reproducible builds.
- No language runtime is needed: the release binary is a static Go binary.
- actionlint checks `run:` scripts with `shellcheck` and Python scripts with `pyflakes` when they are on `PATH`. This Feature installs neither.
- On images without `curl` (for example `debian:latest`), the Feature installs `curl` and `ca-certificates` with apt first.
