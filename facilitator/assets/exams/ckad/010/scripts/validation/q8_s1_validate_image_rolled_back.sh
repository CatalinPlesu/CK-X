#!/bin/bash
# Check that Deployment api-new-c32 in aspen uses the correct image
# nginx:1-alpine again (the misspelled ngnix:1-alpine is rolled back)

NS=aspen
DEPLOY=api-new-c32

JSON=$(kubectl -n $NS get deploy $DEPLOY -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Deployment '$DEPLOY' not found in namespace '$NS'"
  exit 1
fi

IMAGE=$(echo "$JSON" | jq -r '.spec.template.spec.containers[0].image')

if [ "$IMAGE" = "nginx:1-alpine" ]; then
  echo "✅ Deployment '$DEPLOY' uses image 'nginx:1-alpine'"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should use image 'nginx:1-alpine' (got: '$IMAGE'). Check the rollout history and roll back to the working revision"
  exit 1
fi
