#!/bin/bash

# exit on error
set -e

# variables provided by devcontainer-feature (option names are uppercased)
UV_VERSION="${VERSION:-"latest"}"

# The 'install.sh' entrypoint script is always executed as the root user.
# For more details, see https://containers.dev/implementors/features#user-env-var
# uv is installed for the remote user only, into ~/.local/bin.
TARGET_USER="${_REMOTE_USER:-root}"

# A root remote user would put uv into /root, out of reach of everyone else.
if [ "${TARGET_USER}" = "root" ] || [ "$(id -u "${TARGET_USER}")" = "0" ]; then
    echo "ERROR: the remote user is root. This Feature installs uv for a non-root remote user only (set 'remoteUser')."
    exit 1
fi

# Minimal base images ship no curl.
if ! command -v curl >/dev/null 2>&1; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get -y install --no-install-recommends ca-certificates curl
    apt-get clean
    rm -rf /var/lib/apt/lists/*
fi

# Upstream's official installer; astral.sh/uv/<version>/install.sh pins one.
UV_VERSION="${UV_VERSION#v}"
if [ "${UV_VERSION}" = "latest" ]; then
    INSTALLER_URL="https://astral.sh/uv/install.sh"
else
    INSTALLER_URL="https://astral.sh/uv/${UV_VERSION}/install.sh"
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT
curl -fsSL -o "${tmpdir}/install.sh" "${INSTALLER_URL}"
chmod 755 "${tmpdir}"
chmod 644 "${tmpdir}/install.sh"

# Run it as the remote user: uv lands in ~/.local/bin. UV_NO_MODIFY_PATH=1
# keeps the installer out of the shell rc files.
# UV_INSTALL_DIR pins the target, so XDG_* settings in the build env can't
# move it. Both variables apply to this command only.
su "${TARGET_USER}" -c "env UV_NO_MODIFY_PATH=1 UV_INSTALL_DIR=\"\${HOME}/.local/bin\" sh '${tmpdir}/install.sh'"

# Fail the build when uv did not land in ~/.local/bin.
su "${TARGET_USER}" -c '"${HOME}/.local/bin/uv" --version'
echo "Done! uv installed for '${TARGET_USER}'."
