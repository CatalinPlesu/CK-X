#!/bin/bash
# Check that Deployment reporter in cedar-limited declares 4 replicas

NS=cedar-limited
DEPLOY=reporter

REPLICAS=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.spec.replicas}' 2> /dev/null)

if [ "$REPLICAS" = "4" ]; then
  echo "✅ Deployment '$DEPLOY' declares 4 replicas"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should declare 4 replicas (got: '${REPLICAS:-not found}')"
  exit 1
fi
