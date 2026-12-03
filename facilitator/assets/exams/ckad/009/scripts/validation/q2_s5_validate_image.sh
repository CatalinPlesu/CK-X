#!/bin/bash
# Check that the container of Deployment neptune-10ab uses image httpd:2-alpine

NS=neptune
DEPLOY=neptune-10ab

IMAGE=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].image}' 2> /dev/null)

if [ "$IMAGE" = "httpd:2-alpine" ]; then
  echo "✅ Container uses image 'httpd:2-alpine'"
  exit 0
else
  echo "❌ Container image should be 'httpd:2-alpine' (got: '${IMAGE:-not found}')"
  exit 1
fi
