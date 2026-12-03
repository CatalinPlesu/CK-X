#!/bin/bash

# Validate the release history records at least 4 revisions (3 from setup + the rollback)

HIST=$(helm history web-nginx -n helm-roll 2>/dev/null)

if [ -z "$HIST" ]; then
    echo "Error: could not read history for release web-nginx in namespace helm-roll"
    exit 1
fi

REVISIONS=$(printf '%s\n' "$HIST" | grep -Ec '^[[:space:]]*[0-9]+[[:space:]]')

if [ "$REVISIONS" -ge 4 ] 2>/dev/null; then
    echo "Success: release web-nginx has $REVISIONS revisions"
    exit 0
else
    echo "Error: release history has only $REVISIONS revision(s); expected at least 4"
    exit 1
fi
