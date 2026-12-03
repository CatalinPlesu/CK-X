#!/bin/bash
# Check that Pod secret-handler in willow is Running with a ready container

NS=willow
POD=secret-handler

READY=""
for i in $(seq 1 20); do
  READY=$(kubectl -n $NS get pod $POD -o jsonpath='{.status.containerStatuses[0].ready}' 2> /dev/null)
  [ "$READY" = "true" ] && break
  sleep 3
done

if [ "$READY" = "true" ]; then
  echo "✅ Pod '$POD' has a ready container"
  exit 0
else
  echo "❌ Pod '$POD' should be Running with a ready container (got: '${READY:-not found}')"
  exit 1
fi
