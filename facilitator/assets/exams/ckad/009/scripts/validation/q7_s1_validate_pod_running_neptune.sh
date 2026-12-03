#!/bin/bash
# Check that pod webserver-sat-003 is running in namespace neptune

NS=neptune
POD=webserver-sat-003

PHASE=$(kubectl -n $NS get pod $POD -o jsonpath='{.status.phase}' 2> /dev/null)

if [ "$PHASE" = "Running" ]; then
  echo "✅ Pod '$POD' is running in namespace '$NS'"
  exit 0
else
  echo "❌ Pod '$POD' should be running in namespace '$NS' (got: '${PHASE:-not found}')"
  exit 1
fi
