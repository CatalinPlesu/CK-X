#!/bin/bash

# Validate the NEWEST history entry is the deployed rollback targeting revision 2

HIST=$(helm history shop -n q02 2>/dev/null)
if [ -z "$HIST" ]; then
    echo "Error: no history found for release shop in namespace q02"
    exit 1
fi

DEPLOYED_LINE=$(printf '%s\n' "$HIST" | grep -E '[[:blank:]]deployed[[:blank:]]')
if [ -z "$DEPLOYED_LINE" ]; then
    echo "Error: no revision of shop is in status deployed"
    exit 1
fi

MAX=$(printf '%s\n' "$HIST" | awk '$1 ~ /^[0-9]+$/ { if ($1 + 0 > max) max = $1 + 0 } END { print max }')
DEPLOYED_REV=$(printf '%s\n' "$DEPLOYED_LINE" | awk '{print $1}')

if [ "$DEPLOYED_REV" != "$MAX" ]; then
    echo "Error: the deployed revision ($DEPLOYED_REV) is not the newest history entry ($MAX)"
    exit 1
fi

if ! printf '%s\n' "$DEPLOYED_LINE" | grep -q 'Rollback to 2'; then
    echo "Error: the deployed revision description is not 'Rollback to 2' (was 'helm rollback shop 2 -n q02' run?)"
    exit 1
fi

echo "Success: the newest history entry is the deployed rollback to revision 2"
exit 0
