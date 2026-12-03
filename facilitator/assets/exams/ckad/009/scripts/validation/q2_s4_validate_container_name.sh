#!/bin/bash
# Check that the container of Deployment neptune-10ab is named neptune-pod-10ab

NS=neptune
DEPLOY=neptune-10ab

NAME=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].name}' 2> /dev/null)

if [ "$NAME" = "neptune-pod-10ab" ]; then
  echo "✅ Container is named 'neptune-pod-10ab'"
  exit 0
else
  echo "❌ Container name should be 'neptune-pod-10ab' (got: '${NAME:-not found}')"
  exit 1
fi
