#!/bin/bash
# Check that the init container init-con uses image busybox:1

NS=mars
DEPLOY=test-init-container

IMAGE=$(kubectl -n $NS get deployment $DEPLOY -o json 2> /dev/null | jq -r '.spec.template.spec.initContainers[]? | select(.name=="init-con") | .image')

if [ "$IMAGE" = "busybox:1" ]; then
  echo "✅ Init container 'init-con' uses image 'busybox:1'"
  exit 0
else
  echo "❌ Init container 'init-con' should use image 'busybox:1' (got: '${IMAGE:-not found}')"
  exit 1
fi
