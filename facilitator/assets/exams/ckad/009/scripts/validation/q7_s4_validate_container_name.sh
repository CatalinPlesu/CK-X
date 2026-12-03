#!/bin/bash
# Check that the container of pod webserver-sat-003 is named webserver-sat

NS=neptune
POD=webserver-sat-003

NAME=$(kubectl -n $NS get pod $POD -o jsonpath='{.spec.containers[0].name}' 2> /dev/null)

if [ "$NAME" = "webserver-sat" ]; then
  echo "✅ Container is named 'webserver-sat'"
  exit 0
else
  echo "❌ Container name should be 'webserver-sat' (got: '${NAME:-not found}')"
  exit 1
fi
