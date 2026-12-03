#!/bin/bash
# Check that Deployment api-new-c32 in aspen is fully available again (3/3)

NS=aspen
DEPLOY=api-new-c32

READY=""
for i in $(seq 1 25); do
  READY=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)
  [ "$READY" = "3" ] && break
  sleep 3
done

if [ "$READY" = "3" ]; then
  echo "✅ Deployment '$DEPLOY' is fully available (3/3)"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should be fully available with 3 ready replicas (got: '${READY:-0}')"
  exit 1
fi
