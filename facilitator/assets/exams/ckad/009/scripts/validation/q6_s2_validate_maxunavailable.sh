#!/bin/bash
# Check that Deployment cassini has rollingUpdate maxUnavailable 0

NS=mercury
DEPLOY=cassini

UNAVAILABLE=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.strategy.rollingUpdate.maxUnavailable}' 2> /dev/null)

if [ "$UNAVAILABLE" = "0" ]; then
  echo "✅ Deployment '$DEPLOY' has rollingUpdate maxUnavailable 0"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' rollingUpdate maxUnavailable should be 0 (got: '${UNAVAILABLE:-default}')"
  exit 1
fi
