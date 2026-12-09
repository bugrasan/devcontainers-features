#!/bin/bash

# Runs against an auto-generated devcontainer.json that includes the
# 'actionlint' Feature with default options ("version": "latest").
# For more information, see: https://github.com/devcontainers/cli/blob/main/docs/features/test.md
#
#    devcontainer features test -f actionlint --skip-scenarios -i debian:latest .

set -e

source dev-container-features-test-lib

check "actionlint is on PATH" bash -c "command -v actionlint"
check "actionlint -version" bash -c "actionlint -version"

# A valid workflow passes.
check "actionlint passes a valid workflow" bash -c '
    dir="$(mktemp -d)"
    cat > "${dir}/ok.yml" <<"YML"
on: push
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - run: echo hi
YML
    actionlint "${dir}/ok.yml"
'

# An undefined context in an expression is an error; actionlint exits 1.
check "actionlint reports an undefined variable" bash -c '
    dir="$(mktemp -d)"
    cat > "${dir}/bad.yml" <<"YML"
on: push
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - run: echo ${{ nope.value }}
YML
    ! actionlint "${dir}/bad.yml" > "${dir}/out.txt" \
        && grep -q "undefined variable" "${dir}/out.txt"
'

reportResults
