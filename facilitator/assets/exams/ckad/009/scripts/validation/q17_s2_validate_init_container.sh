#!/bin/bash
# Check that Deployment test-init-container has the new init container init-con

NS=mars
DEPLOY=test-init-container

NAME=$(kubectl -n $NS get deployment $DEPLOY -o json 2> /dev/null | jq -r '.spec.template.spec.initContainers[]? | select(.name=="init-con") | .name')

if [ "$NAME" = "init-con" ]; then
  echo "✅ Deployment has init container 'init-con'"
  exit 0
else
  echo "❌ Deployment should have an init container named 'init-con'"
  exit 1
fi
