#!/bin/bash
# Check that Pod project-plt-6cc-api in elm carries label project=plt-6cc-api

NS=elm
POD=project-plt-6cc-api

LABEL=$(kubectl -n $NS get pod $POD -o jsonpath='{.metadata.labels.project}' 2> /dev/null)

if [ "$LABEL" = "plt-6cc-api" ]; then
  echo "✅ Pod '$POD' has label project=plt-6cc-api"
  exit 0
else
  echo "❌ Pod '$POD' should have label project: plt-6cc-api (got: '${LABEL:-none}')"
  exit 1
fi
