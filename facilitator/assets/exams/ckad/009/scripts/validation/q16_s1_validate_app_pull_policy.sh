#!/bin/bash
# Check that the nginx container of Deployment harvester has imagePullPolicy IfNotPresent

NS=titan
DEPLOY=harvester

POLICY=$(kubectl -n $NS get deployment $DEPLOY -o json 2> /dev/null | jq -r '.spec.template.spec.containers[]? | select(.name=="nginx") | .imagePullPolicy')

if [ "$POLICY" = "IfNotPresent" ]; then
  echo "✅ App container 'nginx' has imagePullPolicy 'IfNotPresent'"
  exit 0
else
  echo "❌ App container 'nginx' should have imagePullPolicy 'IfNotPresent' (got: '${POLICY:-default (Always)}')"
  exit 1
fi
