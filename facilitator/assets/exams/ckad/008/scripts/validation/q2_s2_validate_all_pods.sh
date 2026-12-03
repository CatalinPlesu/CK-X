#!/bin/bash

# Validate the cluster-wide listing: one <namespace>/<pod> <STATUS> line per
# pod across all namespaces.

F="/opt/course/2/out/all-pods.txt"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

LINES=$(grep -cE '^[a-z0-9]([a-z0-9-]*[a-z0-9])?/[a-z0-9]([a-z0-9.-]*[a-z0-9])?[[:space:]]+[A-Za-z]+$' "$F")
if [ "${LINES:-0}" -lt 30 ]; then
    echo "Error: $F has only $LINES listing lines - expected one line per pod across ALL namespaces (>= 30)"
    exit 1
fi

if ! grep -q "^kube-system/" "$F"; then
    echo "Error: $F does not include kube-system pods - the listing must span every namespace"
    exit 1
fi

if ! grep -q "^q02/flaky" "$F"; then
    echo "Error: $F does not include q02/flaky"
    exit 1
fi

echo "Success: $F lists pods across all namespaces in <namespace>/<pod> <STATUS> format ($LINES lines)"
exit 0
