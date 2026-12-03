#!/bin/bash
# Check that Deployment walnut-app reads both env vars from ConfigMap
# walnut-config via configMapKeyRef instead of hardcoding them

NS=walnut
DEPLOY=walnut-app

JSON=$(kubectl -n $NS get deploy $DEPLOY -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Deployment '$DEPLOY' not found in namespace '$NS'"
  exit 1
fi

GREETING=$(echo "$JSON" | jq -r '
  [.spec.template.spec.containers[0].env[]? | select(.name=="GREETING")] | .[0] |
  .valueFrom.configMapKeyRef.name == "walnut-config" and
  .valueFrom.configMapKeyRef.key == "greeting" and
  .value == null')
TARGET=$(echo "$JSON" | jq -r '
  [.spec.template.spec.containers[0].env[]? | select(.name=="TARGET")] | .[0] |
  .valueFrom.configMapKeyRef.name == "walnut-config" and
  .valueFrom.configMapKeyRef.key == "target" and
  .value == null')

if [ "$GREETING" = "true" ] && [ "$TARGET" = "true" ]; then
  echo "✅ Deployment '$DEPLOY' reads GREETING and TARGET from ConfigMap 'walnut-config'"
  exit 0
else
  echo "❌ Both env vars GREETING and TARGET should use valueFrom.configMapKeyRef pointing to ConfigMap 'walnut-config' (keys greeting and target), with the hardcoded value removed (GREETING ok: $GREETING, TARGET ok: $TARGET)"
  exit 1
fi
