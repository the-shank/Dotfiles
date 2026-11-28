#!/usr/bin/env bash
# Prints c1/c2/c3/c4 based on which CLAUDE_CODE_OAUTH_TOKEN_<n> the session was
# launched with, for use as a Claude Code statusLine command.
set -euo pipefail
cat >/dev/null # drain stdin JSON, unused

# Claude Code scrubs CLAUDE_CODE_OAUTH_TOKEN from its subprocesses' environment,
# so read it from the environment the claude process was started with.
token=$(tr '\0' '\n' <"/proc/$CLAUDE_PID/environ" | sed -n 's/^CLAUDE_CODE_OAUTH_TOKEN=//p')

for n in 1 2 3 4; do
    var="CLAUDE_CODE_OAUTH_TOKEN_$n"
    if [[ "$token" == "${!var:-unset}" ]]; then
        echo "c$n"
        exit
    fi
done
echo "c?"
