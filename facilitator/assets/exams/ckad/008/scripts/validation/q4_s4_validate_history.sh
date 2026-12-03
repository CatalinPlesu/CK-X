#!/bin/bash

# Validate the revision history still shows the full arc.

REVS=$(kubectl -n q04 rollout history deployment/roll 2> /dev/null | grep -cE "^[0-9]+[[:space:]]")
if [ "${REVS:-0}" -lt 3 ]; then
    echo "Error: deployment roll has only $REVS revisions - expected the full arc (>= 3)"
    exit 1
fi

echo "Success: deployment roll shows $REVS revisions"
exit 0
