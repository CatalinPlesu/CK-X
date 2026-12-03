#!/bin/bash
# Check that PVC moon-pvc-126 has status Pending

NS=moon
PVC=moon-pvc-126

PHASE=$(kubectl -n $NS get pvc $PVC -o jsonpath='{.status.phase}' 2> /dev/null)

if [ "$PHASE" = "Pending" ]; then
  echo "✅ PVC '$PVC' is Pending (waiting for the external provisioner)"
  exit 0
else
  echo "❌ PVC '$PVC' should be Pending (got: '${PHASE:-unknown}')"
  exit 1
fi
