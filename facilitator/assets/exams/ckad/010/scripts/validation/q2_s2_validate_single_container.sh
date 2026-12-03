#!/bin/bash
# Check that Pod pod1 in default has a single container

NS=default
POD=pod1

JSON=$(kubectl -n $NS get pod $POD -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Pod '$POD' not found in namespace '$NS'"
  exit 1
fi

COUNT=$(echo "$JSON" | jq -r '.spec.containers | length')

if [ "$COUNT" = "1" ]; then
  echo "✅ Pod '$POD' has exactly one container"
  exit 0
else
  echo "❌ Pod '$POD' should have a single container (got: $COUNT)"
  exit 1
fi
