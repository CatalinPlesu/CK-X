#!/bin/bash
# Check that Pod pod1 in default is Running

NS=default
POD=pod1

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
