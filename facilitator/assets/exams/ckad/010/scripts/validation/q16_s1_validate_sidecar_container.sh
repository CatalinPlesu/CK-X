#!/bin/bash
# Check that Deployment cleaner in fir has the new logger-con sidecar
# container (as native sidecar in initContainers)

NS=fir
DEPLOY=cleaner

JSON=$(kubectl -n $NS get deploy $DEPLOY -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Deployment '$DEPLOY' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  [.spec.template.spec.initContainers[]? | select(.name=="logger-con")] | length >= 1')

if [ "$RESULT" = "true" ]; then
  echo "✅ Deployment '$DEPLOY' has the logger-con sidecar container"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should have a container 'logger-con' (as a native sidecar under initContainers)"
  exit 1
fi
