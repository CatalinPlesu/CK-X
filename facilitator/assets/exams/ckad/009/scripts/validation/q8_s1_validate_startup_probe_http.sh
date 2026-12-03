#!/bin/bash
# Check that the slow-starter container has a startupProbe with an HTTP call

NS=ceres
DEPLOY=slow-starter

RESULT=$(kubectl -n $NS get deployment $DEPLOY -o json 2> /dev/null | jq -r '.spec.template.spec.containers[0].startupProbe // empty | if .httpGet != null then "found" else empty end')

if [ "$RESULT" = "found" ]; then
  echo "✅ Container has a startupProbe with an httpGet call"
  exit 0
else
  echo "❌ Container should have a startupProbe with an httpGet call"
  exit 1
fi
