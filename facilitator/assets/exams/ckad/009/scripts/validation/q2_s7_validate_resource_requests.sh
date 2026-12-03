#!/bin/bash
# Check that the container of Deployment neptune-10ab has memory request 20Mi

NS=neptune
DEPLOY=neptune-10ab

REQUEST=$(kubectl -n $NS get deployment $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}' 2> /dev/null)

if [ "$REQUEST" = "20Mi" ]; then
  echo "✅ Container has memory request '20Mi'"
  exit 0
else
  echo "❌ Container memory request should be '20Mi' (got: '${REQUEST:-not set}')"
  exit 1
fi
