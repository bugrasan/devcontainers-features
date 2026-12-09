#!/bin/bash

# exit on error
set -e

# variables provided by devcontainer-feature (option names are uppercased)
LIZARD_VERSION="${VERSION:-"latest"}"

# The 'install.sh' entrypoint script is always executed as the root user.
# For more details, see https://containers.dev/implementors/features#user-env-var
# lizard is installed for the remote user, as a uv tool in ~/.local/bin.
TARGET_USER="${_REMOTE_USER:-root}"
TARGET_HOME="${_REMOTE_USER_HOME:-/root}"
USER_PATH="${TARGET_HOME}/.local/bin:${PATH}"

# uv and Python must come from earlier Features or the image.
if ! su "${TARGET_USER}" -c "export PATH='${USER_PATH}'; command -v uv" >/dev/null; then
    echo "ERROR: uv is not on PATH for '${TARGET_USER}'. Add a uv Feature (e.g. ghcr.io/bugrasan/devcontainers-features/uv) before this one."
    exit 1
fi

# Accept both '1.17.31' and 'v1.17.31'.
LIZARD_VERSION="${LIZARD_VERSION#v}"
PACKAGE="lizard"
if [ "${LIZARD_VERSION}" != "latest" ]; then
    PACKAGE="lizard==${LIZARD_VERSION}"
fi

su "${TARGET_USER}" -c "export PATH='${USER_PATH}'; uv tool install '${PACKAGE}' && uv cache clean"

# Fail the build when lizard is missing from uv's tool bin directory
# (~/.local/bin unless uv's settings say otherwise).
TOOL_BIN="$(su "${TARGET_USER}" -c "export PATH='${USER_PATH}'; uv tool dir --bin")"
su "${TARGET_USER}" -c "'${TOOL_BIN}/lizard' --version"
echo "Done! lizard installed for '${TARGET_USER}' in '${TOOL_BIN}'."
