#!/bin/bash
# Check that the container of Deployment neptune-10ab has memory limit 50Mi

NS=neptune
DEPLOY=neptune-10ab

LIMIT=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}' 2> /dev/null)

if [ "$LIMIT" = "50Mi" ]; then
  echo "✅ Container has memory limit '50Mi'"
  exit 0
else
  echo "❌ Container memory limit should be '50Mi' (got: '${LIMIT:-not set}')"
  exit 1
fi
