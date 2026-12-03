#!/bin/bash
# Check the PersistentVolumeClaim maple-project-mapleflower-pvc in maple:
# 2Gi, RWO, no storageClassName

NS=maple
PVC=maple-project-mapleflower-pvc

JSON=$(kubectl -n $NS get pvc $PVC -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ PersistentVolumeClaim '$PVC' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.resources.requests.storage == "2Gi" and
  ([.spec.accessModes[] | select(.=="ReadWriteOnce")] | length) == 1 and
  .spec.storageClassName == null')

if [ "$RESULT" = "true" ]; then
  echo "✅ PersistentVolumeClaim '$PVC' requests 2Gi with ReadWriteOnce and no storageClassName"
  exit 0
else
  echo "❌ PersistentVolumeClaim '$PVC' should request 2Gi with accessMode ReadWriteOnce and no storageClassName"
  exit 1
fi
