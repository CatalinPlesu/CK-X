#!/bin/bash
# Check that Deployment neptune-10ab has 3 replicas

NS=neptune
DEPLOY=neptune-10ab

REPLICAS=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.replicas}' 2> /dev/null)

if [ "$REPLICAS" = "3" ]; then
  echo "✅ Deployment '$DEPLOY' has 3 replicas"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' does not have 3 replicas (got: '${REPLICAS:-not found}')"
  exit 1
fi
