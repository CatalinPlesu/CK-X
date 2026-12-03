#!/bin/bash
# Check that the container of Pod secret-handler in willow mounts the
# secret2 volume at /tmp/secret2

NS=willow
POD=secret-handler

JSON=$(kubectl -n $NS get pod $POD -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Pod '$POD' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  [.spec.containers[0].volumeMounts[]? | select(.mountPath=="/tmp/secret2")] | length >= 1')

if [ "$RESULT" = "true" ]; then
  echo "✅ Container mounts the secret2 volume at /tmp/secret2"
  exit 0
else
  echo "❌ The container should mount the secret2 volume at /tmp/secret2"
  exit 1
fi
