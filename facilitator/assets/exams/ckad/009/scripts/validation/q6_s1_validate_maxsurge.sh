#!/bin/bash
# Check that Deployment cassini has rollingUpdate maxSurge 2

NS=mercury
DEPLOY=cassini

SURGE=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.strategy.rollingUpdate.maxSurge}' 2> /dev/null)

if [ "$SURGE" = "2" ]; then
  echo "✅ Deployment '$DEPLOY' has rollingUpdate maxSurge 2"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' rollingUpdate maxSurge should be 2 (got: '${SURGE:-default}')"
  exit 1
fi
