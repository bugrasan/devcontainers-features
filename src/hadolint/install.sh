#!/bin/bash

# exit on error, also inside pipes
set -eo pipefail

# variables provided by devcontainer-feature (option names are uppercased)
HADOLINT_VERSION="${VERSION:-"latest"}"

# The 'install.sh' entrypoint script is always executed as the root user.
# For more details, see https://containers.dev/implementors/features#user-env-var
RELEASES_REPO="https://github.com/hadolint/hadolint"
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

# curl with retries on transient errors; -f fails the build on HTTP errors.
fetch() {
    curl -fsSL --retry 3 --retry-delay 2 "$@"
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
# (hadolint-linux-<arch>, a static binary; lowercase since 2.13.0).
case "$(uname -m)" in
    x86_64 | amd64) ARCH="x86_64" ;;
    aarch64 | arm64) ARCH="arm64" ;;
    *)
        echo "ERROR: unsupported architecture '$(uname -m)' - hadolint publishes linux x86_64 and arm64 binaries only."
        exit 1
        ;;
esac

# Accept both '2.16.1' and 'v2.16.1'. The asset names carry no version, so
# 'latest' needs no resolving: releases/latest/download/ redirects to it.
HADOLINT_VERSION="${HADOLINT_VERSION#v}"
if [ "${HADOLINT_VERSION}" = "latest" ]; then
    BASE_URL="${RELEASES_REPO}/releases/latest/download"
else
    BASE_URL="${RELEASES_REPO}/releases/download/v${HADOLINT_VERSION}"
fi

ASSET="hadolint-linux-${ARCH}"
echo "Installing hadolint ${HADOLINT_VERSION} (linux/${ARCH})..."

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT
if ! fetch -o "${tmpdir}/${ASSET}" "${BASE_URL}/${ASSET}"; then
    echo "ERROR: could not download ${ASSET}. This Feature supports hadolint 2.13.0 and later (older releases use other asset names)."
    exit 1
fi

# Since 2.15.0 one checksums.sha256 covers all assets; before that each asset
# had its own <asset>.sha256. Try the current layout first.
if ! fetch -o "${tmpdir}/checksums" "${BASE_URL}/checksums.sha256" 2>/dev/null \
    && ! fetch -o "${tmpdir}/checksums" "${BASE_URL}/${ASSET}.sha256"; then
    echo "ERROR: no checksum asset found for ${ASSET} (tried checksums.sha256 and ${ASSET}.sha256)."
    exit 1
fi

# Verify the binary before installing it.
expected="$(expected_sha256 "${tmpdir}/checksums" "${ASSET}")"
actual="$(sha256sum "${tmpdir}/${ASSET}" | cut -d' ' -f1)"
if [ -z "${expected}" ] || [ "${expected}" != "${actual}" ]; then
    echo "ERROR: sha256 mismatch for ${ASSET} (expected '${expected}', got '${actual}')."
    exit 1
fi

install -m 0755 "${tmpdir}/${ASSET}" "${INSTALL_DIR}/hadolint"

# Only clean up apt lists if this script touched apt.
if [ "${APT_UPDATED}" = "true" ]; then
    apt-get clean
    rm -rf /var/lib/apt/lists/*
fi

echo "Done! $("${INSTALL_DIR}/hadolint" --version) installed as '${INSTALL_DIR}/hadolint'."
