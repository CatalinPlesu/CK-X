#!/bin/bash
# Check that the reporter container resources were doubled to 40m cpu and
# 40Mi memory for both requests and limits

NS=cedar-limited
DEPLOY=reporter

JSON=$(kubectl -n $NS get deploy $DEPLOY -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Deployment '$DEPLOY' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.template.spec.containers[0].resources as $r |
  $r.requests.cpu == "40m" and $r.requests.memory == "40Mi" and
  $r.limits.cpu == "40m" and $r.limits.memory == "40Mi"')

if [ "$RESULT" = "true" ]; then
  echo "✅ Container resources doubled: requests and limits are 40m cpu and 40Mi memory"
  exit 0
else
  echo "❌ Container resources should be requests cpu 40m / memory 40Mi and limits cpu 40m / memory 40Mi"
  kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.spec.template.spec.containers[0].resources}' 2> /dev/null
  echo ""
  exit 1
fi
