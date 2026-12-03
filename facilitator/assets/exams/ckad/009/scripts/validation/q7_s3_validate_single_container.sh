#!/bin/bash
# Check that pod webserver-sat-003 in neptune has exactly 1 container

NS=neptune
POD=webserver-sat-003

COUNT=$(kubectl -n $NS get pod $POD -o jsonpath='{.spec.containers}' 2> /dev/null | jq 'length' 2> /dev/null)

if [ "$COUNT" = "1" ]; then
  echo "✅ Pod '$POD' has exactly 1 container"
  exit 0
else
  echo "❌ Pod '$POD' should have exactly 1 container (got: '${COUNT:-unknown}')"
  exit 1
fi
