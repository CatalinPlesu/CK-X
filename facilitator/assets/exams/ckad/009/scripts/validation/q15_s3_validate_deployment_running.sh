#!/bin/bash
# Check that Deployment web-moon is running with all replicas ready

NS=moon
DEPLOY=web-moon

READY=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)

if [ "$READY" = "5" ]; then
  echo "✅ Deployment '$DEPLOY' is running (5 ready replicas)"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should have 5 ready replicas (got: '${READY:-none}')"
  exit 1
fi
