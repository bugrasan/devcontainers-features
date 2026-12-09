# README

currently this repo contains the folling devcontainer features:
- 'structurizr-cli', see [Structurizr-CLI](https://docs.structurizr.com/cli)
- 'twilio-cli', see [Twilio CLI](https://www.twilio.com/docs/twilio-cli)
- 'claude-code', see [Claude Code](https://code.claude.com/docs/en/overview)
- 'pi-dev', see [Pi](https://pi.dev)
- 'speckit', see [GitHub Spec Kit](https://github.com/github/spec-kit)
- 'otel-collector-contrib', see [OpenTelemetry Collector Contrib](https://github.com/open-telemetry/opentelemetry-collector-contrib)
- 'superfile', see [superfile](https://github.com/yorukot/superfile)
- 'herdr', see [herdr](https://github.com/herdrdev/herdr)
- 'scc', see [scc](https://github.com/boyter/scc)
- 'hadolint', see [hadolint](https://github.com/hadolint/hadolint)
- 'actionlint', see [actionlint](https://github.com/rhysd/actionlint)
- 'uv', see [uv](https://docs.astral.sh/uv/)
- 'lizard', see [lizard](https://github.com/terryyin/lizard)


## structurizr-cli
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/structurizr-cli:1": {}
}
```

## twilio-cli
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/twilio-cli:0": {}
}
```

## claude-code
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/claude-code:1": {}
}
```

## pi-dev
Requires Node.js >=22.19.0 and npm - add a Feature that provides them (e.g.
`ghcr.io/devcontainers/features/node`) before this one.
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/pi-dev:2": {}
}
```

## otel-collector-contrib
Installs the OpenTelemetry Collector Contrib distribution (`otelcol-contrib`,
includes the `azuremonitorexporter`) with a default OTLP → Azure Application
Insights pipeline, auto-started on container start. Set the
`APPLICATIONINSIGHTS_CONNECTION_STRING` env var (via `remoteEnv`/`containerEnv`)
and enable VS Code's OTel agent telemetry settings - see the
[feature README](src/otel-collector-contrib/README.md) for the recommended
`github.copilot.chat.otel.*` settings and `containerEnv` wiring.
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/otel-collector-contrib:1": {}
}
```

## speckit
Installs the `specify` CLI (Spec-Driven Development) via uv. Requires Python
3.11+ and uv to already be present - add the `python` Feature and the `uv`
Feature below before this one (both are already in the `devcontainer-base-ai`
image).
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/speckit:1": {}
}
```

## superfile
Installs [superfile](https://github.com/yorukot/superfile), a modern terminal
file manager, from its official GitHub release. The binary is installed under
upstream's command name `spf` (add a `superfile` symlink with
`createAlias`). By default it also writes a container-friendly
`~/.config/superfile/config.toml` for the remote user, whose main job is
turning off superfile's 24h auto-update check so a disposable container never
phones home; that config also defaults `nerdfont` to false, since the terminal
font lives on the host - see the [feature README](src/superfile/README.md) for
that, the optional preview/clipboard/zoxide tools and `cd_on_quit` support.
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/superfile:1": {}
}
```

## herdr
Installs the [herdr](https://github.com/herdrdev/herdr) TUI (`herdr`) and
[herdr-core](https://github.com/herdrdev/herdr-core) (`hc`), the headless core
that keeps programs and agents running in terminals that outlive the viewer.
Both are installed by running upstream's official install scripts unchanged,
as the remote user, into their default `~/.local/bin` (not added to `PATH`),
and both are optional (`installTui`, `installCore`). The herdr TUI script
always installs the latest release; herdr-core can be pinned with
`coreVersion`. By default it also seeds
a container-friendly `~/.config/herdr/config.toml`, adds bash/zsh completions,
and installs the herdr-core agent skill for Claude Code and GitHub Copilot CLI
(herdr's own skill is opt-in). Update checks are off for both by default
(`disableTuiUpdates`, `disableCoreUpdates`). The build must reach `herdr.dev`, `github.com`,
`release-assets.githubusercontent.com`, `releases.herdr.dev`, and
`raw.githubusercontent.com`. Nothing is started; run
`herdr` to begin or reattach to a session. See the
[feature README](src/herdr/README.md) for the options.
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/herdr:3": {}
}
```

## scc
Installs [scc](https://github.com/boyter/scc), a fast code counter with
complexity estimates, from its official GitHub release, checked against
upstream's checksums.
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/scc:1": {}
}
```

## hadolint
Installs [hadolint](https://github.com/hadolint/hadolint), a Dockerfile
linter, as upstream's static binary (no Haskell toolchain, about 56 MB),
checked against upstream's checksums. Supports hadolint 2.13.0 and later.
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/hadolint:1": {}
}
```

## actionlint
Installs [actionlint](https://github.com/rhysd/actionlint), a static checker
for GitHub Actions workflows, from its official GitHub release, checked
against upstream's checksums. It uses `shellcheck` and `pyflakes` from `PATH`
when present; this Feature installs neither.
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/actionlint:1": {}
}
```

## uv
Installs [uv](https://docs.astral.sh/uv/) with upstream's official installer,
for the remote user only (`~/.local/bin`, which must be on `PATH`). Fails when
the remote user is root. Install it after the `python` Feature.
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/uv:1": {}
}
```

## lizard
Installs [lizard](https://github.com/terryyin/lizard), a code complexity
analyzer, as a uv tool for the remote user (`~/.local/bin`). Requires Python
and uv to already be present - add the `python` and `uv` Features before this
one.
```json
"features": {
    "ghcr.io/bugrasan/devcontainers-features/lizard:1": {}
}
```

## Maintainer notes

- **Tests:** `devcontainer features test --features <feature> --base-image mcr.microsoft.com/devcontainers/base:ubuntu .` runs `test/<feature>/test.sh` and every scenario in `test/<feature>/scenarios.json`.
- **herdr and pi-dev install only through upstream's official scripts, unchanged** (`herdr.dev/install.sh`, `releases.herdr.dev/core/install.sh`, `pi.dev/install.sh`), run as the remote user with their default install locations. The Features add no links, no install-directory overrides, and no workarounds around those scripts. pi-dev passes the node Feature's bin directory on `PATH` to its installer (kept from 1.0.1), since `su` resets `PATH`.
