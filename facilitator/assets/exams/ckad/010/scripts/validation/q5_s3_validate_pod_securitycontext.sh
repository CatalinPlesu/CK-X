#!/bin/bash
# Check the Pod level securityContext of the CronJob: runAsNonRoot true and
# runAsUser 1000

NS=aspen
CJ=aspen-beat

JSON=$(kubectl -n $NS get cronjob $CJ -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ CronJob '$CJ' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.jobTemplate.spec.template.spec.securityContext as $sc |
  if $sc.runAsNonRoot == true and $sc.runAsUser == 1000
  then "ok" else "bad" end')

if [ "$RESULT" = "ok" ]; then
  echo "✅ Pod level securityContext has runAsNonRoot: true and runAsUser: 1000"
  exit 0
else
  echo "❌ The Pod level securityContext (spec.jobTemplate.spec.template.spec.securityContext) should set runAsNonRoot: true and runAsUser: 1000"
  exit 1
fi
