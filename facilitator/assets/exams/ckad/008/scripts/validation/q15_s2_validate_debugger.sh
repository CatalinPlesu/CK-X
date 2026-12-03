#!/bin/bash

# Validate the ephemeral debugger container targets pause.

if ! kubectl get pod shellless -n q15 > /dev/null 2>&1; then
    echo "Error: pod shellless does not exist in namespace q15"
    exit 1
fi

DBGIMG=$(kubectl get pod shellless -n q15 -o jsonpath='{.spec.ephemeralContainers[?(@.name=="debugger")].image}' 2> /dev/null)
TARGET=$(kubectl get pod shellless -n q15 -o jsonpath='{.spec.ephemeralContainers[?(@.name=="debugger")].targetContainerName}' 2> /dev/null)

if [ -z "$DBGIMG" ]; then
    echo "Error: no ephemeral container named debugger on pod shellless"
    exit 1
fi
if ! printf '%s' "$DBGIMG" | grep -q "busybox:1.36"; then
    echo "Error: debugger runs '$DBGIMG', expected busybox:1.36"
    exit 1
fi
if [ "$TARGET" != "pause" ]; then
    echo "Error: debugger targets '$TARGET', expected container pause"
    exit 1
fi

echo "Success: ephemeral container debugger (busybox:1.36) targets pause"
exit 0
