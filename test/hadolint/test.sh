#!/bin/bash

# Runs against an auto-generated devcontainer.json that includes the
# 'hadolint' Feature with default options ("version": "latest").
# For more information, see: https://github.com/devcontainers/cli/blob/main/docs/features/test.md
#
#    devcontainer features test -f hadolint --skip-scenarios -i debian:latest .

set -e

source dev-container-features-test-lib

check "hadolint is on PATH" bash -c "command -v hadolint"
check "hadolint --version" bash -c "hadolint --version"

# An untagged base image triggers rule DL3006; hadolint exits non-zero.
check "hadolint reports DL3006" bash -c '
    dir="$(mktemp -d)"
    printf "FROM debian\n" > "${dir}/Dockerfile"
    ! hadolint "${dir}/Dockerfile" > "${dir}/out.txt" \
        && grep -q "DL3006" "${dir}/out.txt"
'

# A pinned base image with nothing else to flag passes.
check "hadolint passes a clean Dockerfile" bash -c '
    dir="$(mktemp -d)"
    printf "FROM debian:13\nCMD [\"bash\"]\n" > "${dir}/Dockerfile"
    hadolint "${dir}/Dockerfile"
'

reportResults
