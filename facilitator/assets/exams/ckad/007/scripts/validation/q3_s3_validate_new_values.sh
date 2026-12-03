#!/bin/bash

# Validate the upgrade ADDED podAnnotations.team platform and resources.limits.cpu 200m

VALUES=$(helm get values api -n q03 2>/dev/null)
if [ -z "$VALUES" ]; then
    echo "Error: could not read user-supplied values of release api"
    exit 1
fi

FAIL=0
printf '%s\n' "$VALUES" | grep -Eq '^[[:space:]]*team:[[:space:]]*platform[[:space:]]*$' \
    || { echo "Error: the values do not show podAnnotations.team platform"; FAIL=1; }
printf '%s\n' "$VALUES" | grep -Eq '^[[:space:]]*cpu:[[:space:]]*200m[[:space:]]*$' \
    || { echo "Error: the values do not show resources.limits.cpu 200m"; FAIL=1; }

if [ "$FAIL" -eq 0 ]; then
    echo "Success: podAnnotations.team platform and resources.limits.cpu 200m were added"
    exit 0
fi
exit 1
