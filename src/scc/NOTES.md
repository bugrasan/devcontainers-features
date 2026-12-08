## How it works

- Downloads the official [scc](https://github.com/boyter/scc) release archive (`scc_Linux_<arch>.tar.gz`, linux `x86_64`/`arm64`), checks it against the release's `checksums.txt`, and installs the binary as `/usr/local/bin/scc`.
- `version: latest` (the default) downloads from `releases/latest/download/`, so the newest release is picked at **build time**. Pin an exact release (`"3.5.0"` or `"v3.5.0"`) for reproducible builds.
- No language runtime is needed: the release binary is a static Go binary.
- On images without `curl` (for example `debian:latest`), the Feature installs `curl` and `ca-certificates` with apt first.
