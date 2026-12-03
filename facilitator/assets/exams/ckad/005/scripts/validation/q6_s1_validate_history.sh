#!/bin/bash

# Validate the release exists and history records at least 5 revisions (the rescue rollback appended one)

if ! helm list -n regatta 2>/dev/null | grep -q regatta-app; then
    echo "Error: release regatta-app not found in namespace regatta"
    exit 1
fi

HIST=$(helm history regatta-app -n regatta 2>/dev/null)
REVISIONS=$(printf '%s\n' "$HIST" | grep -Ec '^[[:space:]]*[0-9]+[[:space:]]')

if [ "$REVISIONS" -ge 5 ] 2>/dev/null; then
    echo "Success: release regatta-app exists with $REVISIONS revisions"
    exit 0
else
    echo "Error: release history has only $REVISIONS revision(s); expected at least 5 (4 from setup + the rescue rollback)"
    exit 1
fi
