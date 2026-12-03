#!/bin/bash
# Check that the sidecar initContainer harvester-side has imagePullPolicy Never

NS=titan
DEPLOY=harvester

POLICY=$(kubectl -n $NS get deployment $DEPLOY -o json 2> /dev/null | jq -r '.spec.template.spec.initContainers[]? | select(.name=="harvester-side") | .imagePullPolicy')

if [ "$POLICY" = "Never" ]; then
  echo "✅ Sidecar 'harvester-side' has imagePullPolicy 'Never'"
  exit 0
else
  echo "❌ Sidecar 'harvester-side' should have imagePullPolicy 'Never' (got: '${POLICY:-default (Always)}')"
  exit 1
fi
