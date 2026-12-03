#!/bin/bash
# Check that PersistentVolumeClaim maple-project-mapleflower-pvc exists in
# maple

NS=maple
PVC=maple-project-mapleflower-pvc

if kubectl -n $NS get pvc $PVC > /dev/null 2>&1; then
  echo "✅ PersistentVolumeClaim '$PVC' exists in namespace '$NS'"
  exit 0
else
  echo "❌ PersistentVolumeClaim '$PVC' not found in namespace '$NS'"
  exit 1
fi
