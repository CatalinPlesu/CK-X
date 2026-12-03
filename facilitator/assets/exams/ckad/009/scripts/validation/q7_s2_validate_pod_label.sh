#!/bin/bash
# Check that pod webserver-sat-003 in neptune has label id=webserver-sat-003

NS=neptune
POD=webserver-sat-003

LABEL=$(kubectl -n $NS get pod $POD -o jsonpath='{.metadata.labels.id}' 2> /dev/null)

if [ "$LABEL" = "$POD" ]; then
  echo "✅ Pod '$POD' has label id=$POD"
  exit 0
else
  echo "❌ Pod '$POD' should have label id=$POD (got: '${LABEL:-not found}')"
  exit 1
fi
