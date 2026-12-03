#!/bin/bash
# Check that Pod secret-handler in willow has a volume sourced from Secret
# secret2

NS=willow
POD=secret-handler

JSON=$(kubectl -n $NS get pod $POD -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Pod '$POD' not found in namespace '$NS'. The modified YAML must be applied"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  [.spec.volumes[]? | select(.secret.secretName=="secret2")] | length >= 1')

if [ "$RESULT" = "true" ]; then
  echo "✅ Pod '$POD' has a volume with secretName secret2"
  exit 0
else
  echo "❌ Pod '$POD' should declare a secret volume with secretName: secret2"
  exit 1
fi
