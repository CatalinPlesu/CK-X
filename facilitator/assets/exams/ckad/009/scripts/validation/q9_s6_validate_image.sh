#!/bin/bash
# Check that the container of Deployment holy-api uses image nginx:1-alpine

NS=pluto
DEPLOY=holy-api

IMAGE=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].image}' 2> /dev/null)

if [ "$IMAGE" = "nginx:1-alpine" ]; then
  echo "✅ Container uses image 'nginx:1-alpine'"
  exit 0
else
  echo "❌ Container image should be 'nginx:1-alpine' (got: '${IMAGE:-not found}')"
  exit 1
fi
