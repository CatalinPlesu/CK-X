#!/bin/bash
# Check that the container of Deployment holy-api is named holy-api-container

NS=pluto
DEPLOY=holy-api

NAME=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].name}' 2> /dev/null)

if [ "$NAME" = "holy-api-container" ]; then
  echo "✅ Container is named 'holy-api-container'"
  exit 0
else
  echo "❌ Container name should be 'holy-api-container' (got: '${NAME:-not found}')"
  exit 1
fi
