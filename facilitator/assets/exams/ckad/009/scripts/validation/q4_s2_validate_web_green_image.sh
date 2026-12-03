#!/bin/bash
# Check that Deployment web-green uses image nginx:1.31-alpine

NS=venus
DEPLOY=web-green

IMAGE=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].image}' 2> /dev/null)

if [ "$IMAGE" = "nginx:1.31-alpine" ]; then
  echo "✅ Deployment 'web-green' uses image 'nginx:1.31-alpine'"
  exit 0
else
  echo "❌ Deployment 'web-green' should use image 'nginx:1.31-alpine' (got: '${IMAGE:-not found}')"
  exit 1
fi
