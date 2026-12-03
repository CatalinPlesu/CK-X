#!/bin/bash
# Check that the CronJob job template uses container beat with image bash:5
# and the echo command

NS=aspen
CJ=aspen-beat

JSON=$(kubectl -n $NS get cronjob $CJ -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ CronJob '$CJ' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.jobTemplate.spec.template.spec.containers[0] as $c |
  if $c.name == "beat" and $c.image == "bash:5" and
     (($c.command // $c.args) == ["sh", "-c", "echo \"beat $(date)\""])
  then "ok" else "bad" end')

if [ "$RESULT" = "ok" ]; then
  echo "✅ Container 'beat' with image 'bash:5' and command 'echo \"beat $(date)\"' configured"
  exit 0
else
  echo "❌ The CronJob job template should have a container named 'beat' with image 'bash:5' running: sh -c 'echo \"beat $(date)\"'"
  exit 1
fi
