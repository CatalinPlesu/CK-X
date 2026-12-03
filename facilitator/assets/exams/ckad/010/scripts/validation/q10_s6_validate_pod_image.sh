#!/bin/bash
# Check that Pod project-plt-6cc-api in elm uses image nginx:1-alpine

NS=elm
POD=project-plt-6cc-api

IMAGE=$(kubectl -n $NS get pod $POD -o jsonpath='{.spec.containers[0].image}' 2> /dev/null)

if [ "$IMAGE" = "nginx:1-alpine" ]; then
  echo "✅ Pod '$POD' uses image 'nginx:1-alpine'"
  exit 0
else
  echo "❌ Pod '$POD' should use image 'nginx:1-alpine' (got: '${IMAGE:-none}')"
  exit 1
fi
