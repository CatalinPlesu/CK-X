#!/bin/bash

# Validate the currently deployed revision is a rollback targeting revision 2

HIST=$(helm history galleon-app -n galleon 2>/dev/null)
DEPLOYED_ROLLBACK=$(printf '%s\n' "$HIST" | grep -E '[[:blank:]]deployed[[:blank:]]' | grep -c 'Rollback to 2')

if [ "$DEPLOYED_ROLLBACK" -ge 1 ] 2>/dev/null; then
    echo "Success: the deployed revision is a rollback to revision 2"
    exit 0
else
    echo "Error: no deployed revision with description 'Rollback to 2' (was helm rollback galleon-app 2 -n galleon run?)"
    exit 1
fi
