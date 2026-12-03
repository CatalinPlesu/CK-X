#!/bin/bash
# Check that the cassini container env APP_VERSION is set to "2"

NS=mercury
DEPLOY=cassini

VALUE=$(kubectl -n $NS get deployment $DEPLOY -o json 2> /dev/null | jq -r '.spec.template.spec.containers[0].env[]? | select(.name=="APP_VERSION") | .value')

if [ "$VALUE" = "2" ]; then
  echo "✅ Container env APP_VERSION is set to '2'"
  exit 0
else
  echo "❌ Container env APP_VERSION should be '2' (got: '${VALUE:-not set}')"
  exit 1
fi
