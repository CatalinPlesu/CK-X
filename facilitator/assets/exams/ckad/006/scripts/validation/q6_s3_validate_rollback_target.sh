#!/bin/bash

# Validate the newest deployed revision is the rollback onto the last stable revision 2

HIST=$(helm history web-nginx -n helm-roll 2>/dev/null)
DEPLOYED_ROLLBACK=$(printf '%s\n' "$HIST" | grep -E '[[:blank:]]deployed[[:blank:]]' | grep -c 'Rollback to 2')

if [ "$DEPLOYED_ROLLBACK" -ge 1 ] 2>/dev/null; then
    echo "Success: the deployed revision is a rollback to the last stable revision 2"
    exit 0
else
    echo "Error: no deployed revision with description 'Rollback to 2' (was helm rollback web-nginx 2 -n helm-roll run?)"
    exit 1
fi
