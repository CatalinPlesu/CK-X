#!/bin/bash
# Check that Pod project-plt-6cc-api in elm is Running

NS=elm
POD=project-plt-6cc-api

PHASE=""
for i in $(seq 1 20); do
  PHASE=$(kubectl -n $NS get pod $POD -o jsonpath='{.status.phase}' 2> /dev/null)
  [ "$PHASE" = "Running" ] && break
  sleep 3
done

if [ "$PHASE" = "Running" ]; then
  echo "✅ Pod '$POD' is Running"
  exit 0
else
  echo "❌ Pod '$POD' should be Running (got: '${PHASE:-not found}')"
  exit 1
fi
