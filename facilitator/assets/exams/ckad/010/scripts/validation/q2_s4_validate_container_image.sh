#!/bin/bash
# Check that the container of Pod pod1 uses image httpd:2-alpine

NS=default
POD=pod1

IMAGE=$(kubectl -n $NS get pod $POD -o jsonpath='{.spec.containers[0].image}' 2> /dev/null)

if [ "$IMAGE" = "httpd:2-alpine" ]; then
  echo "✅ Container uses image 'httpd:2-alpine'"
  exit 0
else
  echo "❌ Container should use image 'httpd:2-alpine' (got: '${IMAGE:-none}')"
  exit 1
fi
