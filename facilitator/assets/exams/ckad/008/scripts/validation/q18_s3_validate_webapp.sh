#!/bin/bash

# Validate release webapp: revision >= 2, 5 running replicas.

sleep 15

REVS=$(helm -n q18 history webapp --max 0 2> /dev/null | grep -cE "^[0-9]+[[:space:]]")
if [ "${REVS:-0}" -lt 2 ]; then
    echo "Error: release webapp has $REVS revision(s) - the upgrade to replicaCount=5 is missing"
    exit 1
fi

STATUS=$(helm -n q18 list -m 1 -f '^webapp$' 2> /dev/null | awk 'NR==2{print tolower($NF)}')
if [ "$STATUS" != "deployed" ]; then
    echo "Error: release webapp status is '$STATUS', expected deployed"
    exit 1
fi

READY=$(kubectl get pods -n q18 -l app.kubernetes.io/instance=webapp --no-headers 2> /dev/null | grep -c "Running")
if [ "${READY:-0}" -lt 5 ] 2> /dev/null; then
    kubectl get pods -n q18 2> /dev/null
    echo "Error: only $READY webapp pods Running, expected 5 after the upgrade"
    exit 1
fi

echo "Success: webapp is deployed at revision $REVS with 5 running replicas"
exit 0
