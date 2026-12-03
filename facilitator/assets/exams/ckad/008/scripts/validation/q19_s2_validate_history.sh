#!/bin/bash

# Validate the helm history shows the rollback.

HIST=$(helm -n q19 history shop 2> /dev/null)
if [ -z "$HIST" ]; then
    echo "Error: cannot read helm history for shop in q19"
    exit 1
fi

REVS=$(printf '%s\n' "$HIST" | grep -cE "^[0-9]+[[:space:]]")
if [ "${REVS:-0}" -lt 3 ]; then
    echo "Error: shop has $REVS revision(s) - no rollback happened"
    exit 1
fi

if ! printf '%s\n' "$HIST" | grep -qi "rollback"; then
    echo "Error: shop history has no rollback entry"
    exit 1
fi

CURRENT=$(printf '%s\n' "$HIST" | awk '$(NF-1) ~ /deployed/ {last=$1} END{print last}')
if [ "${CURRENT:-0}" -lt 3 ]; then
    echo "Error: the current deployed revision is $CURRENT, expected >= 3 (the rollback)"
    exit 1
fi

echo "Success: shop history shows the rollback to a healthy revision"
exit 0
