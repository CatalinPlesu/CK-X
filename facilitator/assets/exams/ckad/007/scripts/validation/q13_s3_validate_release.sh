#!/bin/bash

# Validate the release: deployed, history has >= 3 revisions, newest deployed
# revision is the rollback ('Rollback to 1')

if ! helm list -n q13 2>/dev/null | grep -q web; then
    echo "Error: helm release 'web' not found in namespace q13"
    exit 1
fi

HIST=$(helm history web -n q13 2>/dev/null)
REVISIONS=$(printf '%s\n' "$HIST" | grep -Ec '^[[:space:]]*[0-9]+[[:space:]]')
DEPLOYED_ROLLBACK=$(printf '%s\n' "$HIST" | grep -E '[[:blank:]]deployed[[:blank:]]' | grep -c 'Rollback to 1')

if [ "${REVISIONS:-0}" -lt 3 ] 2>/dev/null; then
    echo "Error: release history has $REVISIONS revision(s); expected at least 3 (install, upgrade, rollback)"
    exit 1
fi
if [ "${DEPLOYED_ROLLBACK:-0}" -lt 1 ] 2>/dev/null; then
    echo "Error: no deployed revision with description 'Rollback to 1' - was 'helm rollback web 1 -n q13' run?"
    exit 1
fi

echo "Success: release web is deployed with $REVISIONS revisions and the newest deployed one is 'Rollback to 1'"
exit 0
