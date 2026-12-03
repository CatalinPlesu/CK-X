#!/bin/bash

# Validate the PVC is Bound with storageClassName manual.

if ! kubectl get pvc data-pvc -n q19 > /dev/null 2>&1; then
    echo "Error: PVC data-pvc does not exist in namespace q19"
    exit 1
fi

PHASE=$(kubectl get pvc data-pvc -n q19 -o jsonpath='{.status.phase}' 2> /dev/null)
SC=$(kubectl get pvc data-pvc -n q19 -o jsonpath='{.spec.storageClassName}' 2> /dev/null)

if [ "$PHASE" != "Bound" ]; then
    kubectl describe pvc data-pvc -n q19 2> /dev/null | tail -5
    echo "Error: PVC data-pvc is '$PHASE', expected Bound (fix the storageClassName to manual)"
    exit 1
fi
if [ "$SC" != "manual" ]; then
    echo "Error: PVC storageClassName is '$SC', expected manual to match PV data-pv"
    exit 1
fi

echo "Success: data-pvc is Bound against storageClass manual"
exit 0
