#!/bin/bash

# exit on error, also inside pipes
set -eo pipefail

# variables provided by devcontainer-feature (option names are uppercased)
SCC_VERSION="${VERSION:-"latest"}"

# The 'install.sh' entrypoint script is always executed as the root user.
# For more details, see https://containers.dev/implementors/features#user-env-var
RELEASES_REPO="https://github.com/boyter/scc"
INSTALL_DIR="/usr/local/bin"

APT_UPDATED="false"

# Install packages via apt, running 'apt-get update' at most once.
apt_install() {
    export DEBIAN_FRONTEND=noninteractive
    if [ "${APT_UPDATED}" != "true" ]; then
        apt-get update -y
        APT_UPDATED="true"
    fi
    apt-get -y install --no-install-recommends "$@"
}

# curl with retries on any error; -f fails the build on HTTP errors.
fetch() {
    curl -fsSL --retry 3 --retry-delay 2 --retry-all-errors "$@"
}

# Print the sha256 that a checksums file lists for one file name. Accepts
# both '<hash>  <name>' and the binary-mode '<hash> *<name>' line formats.
expected_sha256() {
    awk -v f="$2" '{ n = $2; sub(/^\*/, "", n); if (n == f) print $1 }' "$1"
}

# Minimal base images (debian:latest, ubuntu:latest) ship no curl.
if ! command -v curl >/dev/null 2>&1; then
    apt_install ca-certificates curl
fi

# Map the machine architecture to upstream's asset names
# (scc_Linux_<arch>.tar.gz, built by goreleaser).
case "$(uname -m)" in
    x86_64 | amd64) ARCH="x86_64" ;;
    aarch64 | arm64) ARCH="arm64" ;;
    *)
        echo "ERROR: unsupported architecture '$(uname -m)' - this Feature installs the linux x86_64 and arm64 releases only."
        exit 1
        ;;
esac

# Accept both '3.5.0' and 'v3.5.0'. The asset names carry no version, so
# 'latest' needs no resolving: releases/latest/download/ redirects to it.
SCC_VERSION="${SCC_VERSION#v}"
if [ "${SCC_VERSION}" = "latest" ]; then
    BASE_URL="${RELEASES_REPO}/releases/latest/download"
else
    BASE_URL="${RELEASES_REPO}/releases/download/v${SCC_VERSION}"
fi

ASSET="scc_Linux_${ARCH}.tar.gz"
echo "Installing scc ${SCC_VERSION} (linux/${ARCH})..."

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT
fetch -o "${tmpdir}/${ASSET}" "${BASE_URL}/${ASSET}"
fetch -o "${tmpdir}/checksums.txt" "${BASE_URL}/checksums.txt"

# Verify the archive against upstream's checksums.txt before installing it.
expected="$(expected_sha256 "${tmpdir}/checksums.txt" "${ASSET}")"
actual="$(sha256sum "${tmpdir}/${ASSET}" | cut -d' ' -f1)"
if [ -z "${expected}" ] || [ "${expected}" != "${actual}" ]; then
    echo "ERROR: sha256 mismatch for ${ASSET} (expected '${expected}', got '${actual}')."
    exit 1
fi

tar -xzf "${tmpdir}/${ASSET}" -C "${tmpdir}" scc
install -m 0755 "${tmpdir}/scc" "${INSTALL_DIR}/scc"

# Only clean up apt lists if this script touched apt.
if [ "${APT_UPDATED}" = "true" ]; then
    apt-get clean
    rm -rf /var/lib/apt/lists/*
fi

echo "Done! $("${INSTALL_DIR}/scc" --version) installed as '${INSTALL_DIR}/scc'."
