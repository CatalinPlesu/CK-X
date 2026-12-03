#!/bin/bash
# Check that the container of pod webserver-sat-003 uses image nginx:1-alpine

NS=neptune
POD=webserver-sat-003

IMAGE=$(kubectl -n $NS get pod $POD -o jsonpath='{.spec.containers[0].image}' 2> /dev/null)

if [ "$IMAGE" = "nginx:1-alpine" ]; then
  echo "✅ Container uses image 'nginx:1-alpine'"
  exit 0
else
  echo "❌ Container image should be 'nginx:1-alpine' (got: '${IMAGE:-not found}')"
  exit 1
fi
