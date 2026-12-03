#!/bin/bash
# Check that LimitRange cedar-bounds in cedar-limited allows containers up to
# 40m cpu and 40Mi memory

NS=cedar-limited
LR=cedar-bounds

JSON=$(kubectl -n $NS get limitrange $LR -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ LimitRange '$LR' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.limits[0].max.cpu == "40m" and .spec.limits[0].max.memory == "40Mi"')

if [ "$RESULT" = "true" ]; then
  echo "✅ LimitRange '$LR' max raised to 40m cpu and 40Mi memory"
  exit 0
else
  echo "❌ LimitRange '$LR' should set max cpu: 40m and memory: 40Mi"
  kubectl -n $NS get limitrange $LR -o jsonpath='{.spec.limits[0].max}' 2> /dev/null
  echo ""
  exit 1
fi
