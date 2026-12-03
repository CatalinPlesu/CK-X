#!/bin/bash
# Check that StorageClass moon-retain is correctly defined
# (provisioner moon-retainer, reclaimPolicy Retain)

SC=moon-retain

PROVISIONER=$(kubectl get storageclass $SC -o jsonpath='{.provisioner}' 2> /dev/null)
POLICY=$(kubectl get storageclass $SC -o jsonpath='{.reclaimPolicy}' 2> /dev/null)

if [ "$PROVISIONER" = "moon-retainer" ] && [ "$POLICY" = "Retain" ]; then
  echo "✅ StorageClass '$SC' uses provisioner 'moon-retainer' and reclaimPolicy 'Retain'"
  exit 0
else
  echo "❌ StorageClass '$SC' should use provisioner 'moon-retainer' and reclaimPolicy 'Retain' (got provisioner: '${PROVISIONER:-not set}', reclaimPolicy: '${POLICY:-not set}')"
  exit 1
fi
