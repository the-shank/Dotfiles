#!/usr/bin/env bash
# Prints c1/c2/c3/c4 based on which CLAUDE_CODE_OAUTH_TOKEN_<n> the session was
# launched with, for use as a Claude Code statusLine command.
set -euo pipefail
cat >/dev/null # drain stdin JSON, unused

for n in 1 2 3 4; do
    var="CLAUDE_CODE_OAUTH_TOKEN_$n"
    if [[ "${CLAUDE_CODE_OAUTH_TOKEN:-}" == "${!var:-unset}" ]]; then
        echo "c$n"
        exit
    fi
done
echo "c?"
