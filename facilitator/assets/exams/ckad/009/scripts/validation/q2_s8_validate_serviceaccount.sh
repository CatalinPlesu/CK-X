#!/bin/bash
# Check that the pods of Deployment neptune-10ab run under ServiceAccount neptune-sa-v2

NS=neptune
DEPLOY=neptune-10ab

SA=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.serviceAccountName}' 2> /dev/null)

if [ "$SA" = "neptune-sa-v2" ]; then
  echo "✅ Template uses ServiceAccount 'neptune-sa-v2'"
  exit 0
else
  echo "❌ Template should use ServiceAccount 'neptune-sa-v2' (got: '${SA:-default}')"
  exit 1
fi
