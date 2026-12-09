#!/bin/bash

# Runs against an auto-generated devcontainer.json that includes the 'scc'
# Feature with default options ("version": "latest").
# For more information, see: https://github.com/devcontainers/cli/blob/main/docs/features/test.md
#
#    devcontainer features test -f scc --skip-scenarios -i debian:latest .

set -e

source dev-container-features-test-lib

check "scc is on PATH" bash -c "command -v scc"
check "scc --version" bash -c "scc --version"

# Count a one-line shell script: scc must detect the language.
check "scc counts a shell script" bash -c '
    dir="$(mktemp -d)"
    printf "#!/bin/bash\necho hi\n" > "${dir}/hello.sh"
    scc "${dir}" | grep -q "Shell"
'

reportResults
