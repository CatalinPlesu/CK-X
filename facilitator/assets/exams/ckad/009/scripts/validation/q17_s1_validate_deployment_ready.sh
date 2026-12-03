#!/bin/bash
# Check that Deployment test-init-container exists with 1 ready replica

NS=mars
DEPLOY=test-init-container

if ! kubectl -n $NS get deployment $DEPLOY &> /dev/null; then
  echo "❌ Deployment '$DEPLOY' not found in namespace '$NS'"
  exit 1
fi

READY=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)

if [ "$READY" = "1" ]; then
  echo "✅ Deployment '$DEPLOY' exists with 1 ready replica"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should have 1 ready replica (got: '${READY:-none}')"
  exit 1
fi
