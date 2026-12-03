#!/bin/bash
# Check that Deployment api-new-c32 in aspen has 3 up-to-date replicas

NS=aspen
DEPLOY=api-new-c32

UPDATED=""
for i in $(seq 1 20); do
  UPDATED=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.status.updatedReplicas}' 2> /dev/null)
  [ "$UPDATED" = "3" ] && break
  sleep 3
done

if [ "$UPDATED" = "3" ]; then
  echo "✅ Deployment '$DEPLOY' has 3 up-to-date replicas"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should have 3 up-to-date replicas (got: '${UPDATED:-0}')"
  exit 1
fi
