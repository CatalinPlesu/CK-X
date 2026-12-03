#!/bin/bash
# Check that pod mystery-pod has an ephemeral debug container named debugger
# with image bash:5

NS=triton
POD=mystery-pod

RESULT=$(kubectl -n $NS get pod $POD -o json 2> /dev/null | jq -r '[.spec.ephemeralContainers[]? | select(.name=="debugger" and .image=="bash:5")] | length')

if [ "$RESULT" -ge 1 ] 2> /dev/null; then
  echo "✅ Pod '$POD' has debug container 'debugger' with image 'bash:5'"
  exit 0
else
  echo "❌ Pod '$POD' should have an ephemeral container named 'debugger' with image 'bash:5' (tip: the name must be exactly 'debugger')"
  exit 1
fi
