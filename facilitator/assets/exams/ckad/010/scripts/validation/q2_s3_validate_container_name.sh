#!/bin/bash
# Check that the container of Pod pod1 is named pod1-container

NS=default
POD=pod1

NAME=$(kubectl -n $NS get pod $POD -o jsonpath='{.spec.containers[0].name}' 2> /dev/null)

if [ "$NAME" = "pod1-container" ]; then
  echo "✅ Container is named 'pod1-container'"
  exit 0
else
  echo "❌ Container should be named 'pod1-container' (got: '${NAME:-none}')"
  exit 1
fi
