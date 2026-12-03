#!/bin/bash
# Check that Deployment neptune-10ab has 3 ready replicas

NS=neptune
DEPLOY=neptune-10ab

READY=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)

if [ "$READY" = "3" ]; then
  echo "✅ Deployment '$DEPLOY' has 3 ready replicas"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' does not have 3 ready replicas (got: '${READY:-none}')"
  exit 1
fi
