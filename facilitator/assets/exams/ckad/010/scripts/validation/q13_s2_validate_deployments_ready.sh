#!/bin/bash
# Check that Deployments api and frontend exist in cedar with their replicas
# ready

NS=cedar

for DEPLOY in api frontend; do
  JSON=$(kubectl -n $NS get deploy $DEPLOY -o json 2> /dev/null)
  if [ -z "$JSON" ]; then
    echo "❌ Deployment '$DEPLOY' not found in namespace '$NS'"
    exit 1
  fi
  DESIRED=$(echo "$JSON" | jq -r '.spec.replicas')
  READY=$(echo "$JSON" | jq -r '.status.readyReplicas // 0')
  if [ "$READY" != "$DESIRED" ] || [ "$DESIRED" = "0" ]; then
    echo "❌ Deployment '$DEPLOY' should have its replicas ready (desired: $DESIRED, ready: $READY)"
    exit 1
  fi
done

echo "✅ Deployments 'api' and 'frontend' exist with all replicas ready"
exit 0
