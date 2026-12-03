#!/bin/bash

# Validate the fixed lockdown.yaml file itself: server dry-run must pass and
# the hardening + replicas must be present.

DF="/opt/course/12/lockdown.yaml"
if [ ! -f "$DF" ]; then
    echo "Error: $DF does not exist"
    exit 1
fi

if ! kubectl apply --dry-run=server -f "$DF" > /dev/null 2>&1; then
    echo "Error: kubectl apply --dry-run=server on $DF fails - fix the file itself"
    exit 1
fi

RU=$(grep -cE "runAsUser:[[:space:]]*101" "$DF")
RN=$(grep -cE "runAsNonRoot:[[:space:]]*true" "$DF")
DROP=$(grep -cE "drop:" "$DF")
ALLC=$(grep -cE "ALL" "$DF")
ADD=$(grep -cE "NET_ADMIN" "$DF")
RO=$(grep -cE "readOnlyRootFilesystem:[[:space:]]*true" "$DF")
APE=$(grep -cE "allowPrivilegeEscalation:[[:space:]]*false" "$DF")
REPL=$(grep -cE "replicas:[[:space:]]*2" "$DF")

if [ "$RU" -lt 1 ] || [ "$RN" -lt 1 ] || [ "$DROP" -lt 1 ] || [ "$ALLC" -lt 1 ] || [ "$ADD" -lt 1 ] || [ "$RO" -lt 1 ] || [ "$APE" -lt 1 ]; then
    echo "Error: $DF is missing hardening fields (runAsUser 101 / runAsNonRoot / drop ALL / NET_ADMIN / readOnlyRootFilesystem / allowPrivilegeEscalation false)"
    exit 1
fi
if [ "$REPL" -lt 1 ]; then
    echo "Error: $DF does not scale the deployment to 2 replicas"
    exit 1
fi

echo "Success: $DF carries the full hardening and replicas 2 and passes a server dry-run"
exit 0
