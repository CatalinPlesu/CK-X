#!/bin/bash
# Check that Deployment api-new-c32 in aspen declares 3 replicas

NS=aspen
DEPLOY=api-new-c32

REPLICAS=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.spec.replicas}' 2> /dev/null)

if [ "$REPLICAS" = "3" ]; then
  echo "✅ Deployment '$DEPLOY' declares 3 replicas"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should declare 3 replicas (got: '${REPLICAS:-not found}')"
  exit 1
fi
