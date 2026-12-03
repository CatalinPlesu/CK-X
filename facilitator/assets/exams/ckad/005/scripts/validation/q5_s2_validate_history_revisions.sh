#!/bin/bash

# Validate the history grew to at least 4 revisions (install + upgrade + broken upgrade + rollback)

HIST=$(helm history galleon-app -n galleon 2>/dev/null)
REVISIONS=$(printf '%s\n' "$HIST" | grep -Ec '^[[:space:]]*[0-9]+[[:space:]]')

if [ "$REVISIONS" -ge 4 ] 2>/dev/null; then
    echo "Success: release history has $REVISIONS revisions"
    exit 0
else
    echo "Error: release history has only $REVISIONS revision(s); expected at least 4 (install + upgrade + broken upgrade + rollback)"
    exit 1
fi
