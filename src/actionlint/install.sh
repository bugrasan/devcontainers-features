#!/bin/bash

# exit on error, also inside pipes
set -eo pipefail

# variables provided by devcontainer-feature (option names are uppercased)
ACTIONLINT_VERSION="${VERSION:-"latest"}"

# The 'install.sh' entrypoint script is always executed as the root user.
# For more details, see https://containers.dev/implementors/features#user-env-var
RELEASES_REPO="https://github.com/rhysd/actionlint"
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
# (actionlint_<version>_linux_<arch>.tar.gz, built by goreleaser).
case "$(uname -m)" in
    x86_64 | amd64) ARCH="amd64" ;;
    aarch64 | arm64) ARCH="arm64" ;;
    *)
        echo "ERROR: unsupported architecture '$(uname -m)' - this Feature installs the linux amd64 and arm64 releases only."
        exit 1
        ;;
esac

# Accept both '1.7.12' and 'v1.7.12'.
ACTIONLINT_VERSION="${ACTIONLINT_VERSION#v}"

# The asset names carry the version, so resolve 'latest' to one. The
# releases/latest page redirects to .../releases/tag/v<X.Y.Z>; following it
# avoids the unauthenticated GitHub API rate limit (60 requests/hour per IP).
# The API stays as a fallback.
if [ "${ACTIONLINT_VERSION}" = "latest" ]; then
    tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "${RELEASES_REPO}/releases/latest" | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+$' || true)"
    if [ -z "${tag}" ]; then
        echo "Falling back to the GitHub API to resolve the latest release..."
        tag="$(curl -fsSL "https://api.github.com/repos/rhysd/actionlint/releases/latest" | grep -oE '"tag_name":\s*"v[0-9]+\.[0-9]+\.[0-9]+"' | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+' || true)"
    fi
    if [ -z "${tag}" ]; then
        echo "ERROR: could not resolve the latest actionlint release. Pin an exact version via the 'version' option instead."
        exit 1
    fi
    ACTIONLINT_VERSION="${tag#v}"
fi

BASE_URL="${RELEASES_REPO}/releases/download/v${ACTIONLINT_VERSION}"
ASSET="actionlint_${ACTIONLINT_VERSION}_linux_${ARCH}.tar.gz"
CHECKSUMS="actionlint_${ACTIONLINT_VERSION}_checksums.txt"
echo "Installing actionlint ${ACTIONLINT_VERSION} (linux/${ARCH})..."

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT
fetch -o "${tmpdir}/${ASSET}" "${BASE_URL}/${ASSET}"
fetch -o "${tmpdir}/${CHECKSUMS}" "${BASE_URL}/${CHECKSUMS}"

# Verify the archive against upstream's checksums file before installing it.
expected="$(expected_sha256 "${tmpdir}/${CHECKSUMS}" "${ASSET}")"
actual="$(sha256sum "${tmpdir}/${ASSET}" | cut -d' ' -f1)"
if [ -z "${expected}" ] || [ "${expected}" != "${actual}" ]; then
    echo "ERROR: sha256 mismatch for ${ASSET} (expected '${expected}', got '${actual}')."
    exit 1
fi

tar -xzf "${tmpdir}/${ASSET}" -C "${tmpdir}" actionlint
install -m 0755 "${tmpdir}/actionlint" "${INSTALL_DIR}/actionlint"

# Only clean up apt lists if this script touched apt.
if [ "${APT_UPDATED}" = "true" ]; then
    apt-get clean
    rm -rf /var/lib/apt/lists/*
fi

echo "Done! actionlint $("${INSTALL_DIR}/actionlint" -version | head -n 1) installed as '${INSTALL_DIR}/actionlint'."
