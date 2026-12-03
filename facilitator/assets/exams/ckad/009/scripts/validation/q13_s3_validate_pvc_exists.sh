#!/bin/bash
# Check that PersistentVolumeClaim moon-pvc-126 exists

NS=moon
PVC=moon-pvc-126

if kubectl -n $NS get pvc $PVC &> /dev/null; then
  echo "✅ PersistentVolumeClaim '$PVC' exists in namespace '$NS'"
  exit 0
else
  echo "❌ PersistentVolumeClaim '$PVC' not found in namespace '$NS'"
  exit 1
fi
