#!/bin/bash
# Check that Deployment harvester has 1 ready pod (both containers up)

NS=titan
DEPLOY=harvester

READY=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)

if [ "$READY" = "1" ]; then
  echo "✅ Deployment '$DEPLOY' has 1 ready pod"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should have 1 ready pod (got: '${READY:-none}')"
  exit 1
fi
