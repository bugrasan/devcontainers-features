## How it works

- Downloads the official [hadolint](https://github.com/hadolint/hadolint) release binary (`hadolint-linux-<arch>`, linux `x86_64`/`arm64`), checks its sha256, and installs it as `/usr/local/bin/hadolint`.
- The release binary is statically linked, so the image needs no Haskell toolchain or runtime. It is large (about 56 MB for 2.15.1 on x86_64) because the Haskell runtime and ShellCheck are compiled into it.
- `version: latest` (the default) downloads from `releases/latest/download/`, so the newest release is picked at **build time**. Pin an exact release (`"2.14.0"` or `"v2.14.0"`) for reproducible builds.
- Supported versions: 2.13.0 and later. Older releases name their assets `hadolint-Linux-<arch>`.
- Checksums: releases since 2.15.0 ship one `checksums.sha256`; older ones ship `<asset>.sha256`. The Feature tries the first and falls back to the second.
- On images without `curl` (for example `debian:latest`), the Feature installs `curl` and `ca-certificates` with apt first.
