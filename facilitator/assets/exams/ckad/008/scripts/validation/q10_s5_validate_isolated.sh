#!/bin/bash

# Validate the isolated pod does not automount a service account token.

if ! kubectl get pod isolated -n q10 > /dev/null 2>&1; then
    echo "Error: pod isolated does not exist in namespace q10"
    exit 1
fi

AUTOMOUNT=$(kubectl get pod isolated -n q10 -o jsonpath='{.spec.automountServiceAccountToken}' 2> /dev/null)
if [ "$AUTOMOUNT" != "false" ]; then
    echo "Error: pod isolated has automountServiceAccountToken '$AUTOMOUNT', expected false"
    exit 1
fi

PHASE=$(kubectl get pod isolated -n q10 -o jsonpath='{.status.phase}' 2> /dev/null)
if [ "$PHASE" != "Running" ]; then
    echo "Error: pod isolated is in phase '$PHASE', expected Running"
    exit 1
fi

echo "Success: pod isolated runs with automountServiceAccountToken false"
exit 0
