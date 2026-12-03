#!/bin/bash
# Check that Deployment slow-starter has 1 ready pod

NS=ceres
DEPLOY=slow-starter

READY=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)

if [ "$READY" = "1" ]; then
  echo "✅ Deployment '$DEPLOY' has 1 ready pod"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should have 1 ready pod (got: '${READY:-none}')"
  exit 1
fi
