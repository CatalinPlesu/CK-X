#!/bin/bash
# Check the PersistentVolume maple-project-mapleflower-pv: 2Gi, RWO, hostPath
# /Volumes/Data, no storageClassName

PV=maple-project-mapleflower-pv

JSON=$(kubectl get pv $PV -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ PersistentVolume '$PV' not found"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.capacity.storage == "2Gi" and
  ([.spec.accessModes[] | select(.=="ReadWriteOnce")] | length) == 1 and
  .spec.hostPath.path == "/Volumes/Data" and
  .spec.storageClassName == null')

if [ "$RESULT" = "true" ]; then
  echo "✅ PersistentVolume '$PV' has 2Gi, ReadWriteOnce, hostPath /Volumes/Data and no storageClassName"
  exit 0
else
  echo "❌ PersistentVolume '$PV' should have capacity 2Gi, accessMode ReadWriteOnce, hostPath /Volumes/Data and no storageClassName"
  exit 1
fi
