#!/bin/bash
# Check the readinessProbe of pod6: exec against /tmp/ready with
# initialDelaySeconds 5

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
  if ($cmd | contains("/tmp/ready")) and ($p.initialDelaySeconds == 5)
  then "ok" else "bad" end')

if [ "$RESULT" = "ok" ]; then
  echo "✅ readinessProbe checks /tmp/ready with initialDelaySeconds 5"
  exit 0
else
  echo "❌ readinessProbe should execute against /tmp/ready with initialDelaySeconds: 5"
  exit 1
fi
