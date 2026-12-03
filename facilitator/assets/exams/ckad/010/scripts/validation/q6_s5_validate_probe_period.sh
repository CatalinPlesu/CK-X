#!/bin/bash
# Check the readinessProbe of pod6: periodSeconds 10

NS=default
POD=pod6

JSON=$(kubectl -n $NS get pod $POD -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Pod '$POD' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.containers[0].readinessProbe as $p |
  (($p.exec.command // []) | join(" ")) as $cmd |
  if ($cmd | contains("/tmp/ready")) and ($p.periodSeconds == 10)
  then "ok" else "bad" end')

if [ "$RESULT" = "ok" ]; then
  echo "✅ readinessProbe has periodSeconds 10"
  exit 0
else
  echo "❌ readinessProbe should set periodSeconds: 10"
  exit 1
fi
