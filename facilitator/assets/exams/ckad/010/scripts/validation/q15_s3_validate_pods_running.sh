#!/bin/bash
# Check that 4 reporter Pods in cedar-limited are Running

NS=cedar-limited
DEPLOY=reporter

READY=""
for i in $(seq 1 25); do
  READY=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)
  [ "$READY" = "4" ] && break
  sleep 3
done

if [ "$READY" = "4" ]; then
  echo "✅ 4 reporter Pods are Running"
  exit 0
else
  echo "❌ 4 reporter Pods should be Running (got: '${READY:-0}'). The quota or limit range may still block them"
  exit 1
fi
