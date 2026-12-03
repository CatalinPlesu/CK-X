#!/bin/bash
# Check that PVC moon-pvc-126 is correctly defined
# (storageClassName moon-retain, accessModes ReadWriteOnce, 3Gi)

NS=moon
PVC=moon-pvc-126

SC=$(kubectl -n $NS get pvc $PVC -o jsonpath='{.spec.storageClassName}' 2> /dev/null)
MODES=$(kubectl -n $NS get pvc $PVC -o jsonpath='{.spec.accessModes[0]}' 2> /dev/null)
STORAGE=$(kubectl -n $NS get pvc $PVC -o jsonpath='{.spec.resources.requests.storage}' 2> /dev/null)

if [ "$SC" = "moon-retain" ] && [ "$MODES" = "ReadWriteOnce" ] && [ "$STORAGE" = "3Gi" ]; then
  echo "✅ PVC '$PVC' uses storageClass 'moon-retain', accessMode 'ReadWriteOnce' and 3Gi"
  exit 0
else
  echo "❌ PVC '$PVC' should use storageClass 'moon-retain', accessMode 'ReadWriteOnce' and 3Gi (got storageClassName: '${SC:-not set}', accessModes: '${MODES:-not set}', storage: '${STORAGE:-not set}')"
  exit 1
fi
