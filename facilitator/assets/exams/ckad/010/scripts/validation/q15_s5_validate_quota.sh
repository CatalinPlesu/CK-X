#!/bin/bash
# Check that ResourceQuota cedar-quota in cedar-limited allows exactly 5
# Pods of 40m/40Mi (200m cpu and 200Mi memory)

NS=cedar-limited
RQ=cedar-quota

JSON=$(kubectl -n $NS get resourcequota $RQ -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ ResourceQuota '$RQ' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.hard["requests.cpu"] == "200m" and .spec.hard["requests.memory"] == "200Mi"')

if [ "$RESULT" = "true" ]; then
  echo "✅ ResourceQuota '$RQ' hard raised to 200m cpu and 200Mi memory (exactly 5 Pods of 40m/40Mi)"
  exit 0
else
  echo "❌ ResourceQuota '$RQ' should set requests.cpu: 200m and requests.memory: 200Mi"
  kubectl -n $NS get resourcequota $RQ -o jsonpath='{.spec.hard}' 2> /dev/null
  echo ""
  exit 1
fi
