#!/bin/bash
# Check that the Deployment template carries the same label as the pod (id: holy-api)

NS=pluto
DEPLOY=holy-api

LABEL=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.metadata.labels.id}' 2> /dev/null)

if [ "$LABEL" = "holy-api" ]; then
  echo "✅ Deployment template has label id: holy-api"
  exit 0
else
  echo "❌ Deployment template should have label id: holy-api (got: '${LABEL:-not found}')"
  exit 1
fi
