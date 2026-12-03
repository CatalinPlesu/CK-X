#!/bin/bash
# Check that Pod pod6 exists in default with image busybox:1 and the
# touch/sleep command

NS=default
POD=pod6

JSON=$(kubectl -n $NS get pod $POD -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Pod '$POD' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.containers[0] as $c |
  (($c.command // []) + ($c.args // []) | join(" ")) as $cmd |
  if $c.image == "busybox:1" and ($cmd | contains("touch /tmp/ready")) and ($cmd | contains("sleep 1d"))
  then "ok" else "bad" end')

if [ "$RESULT" = "ok" ]; then
  echo "✅ Pod '$POD' runs busybox:1 with the touch and sleep command"
  exit 0
else
  echo "❌ Pod '$POD' should run image 'busybox:1' with command: sh -c 'touch /tmp/ready && sleep 1d'"
  exit 1
fi
