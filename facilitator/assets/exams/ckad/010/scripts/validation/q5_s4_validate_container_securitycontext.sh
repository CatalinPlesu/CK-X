#!/bin/bash
# Check the container level securityContext of the CronJob:
# allowPrivilegeEscalation false and readOnlyRootFilesystem true

NS=aspen
CJ=aspen-beat

JSON=$(kubectl -n $NS get cronjob $CJ -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ CronJob '$CJ' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.jobTemplate.spec.template.spec.containers[0].securityContext as $sc |
  if $sc.allowPrivilegeEscalation == false and $sc.readOnlyRootFilesystem == true
  then "ok" else "bad" end')

if [ "$RESULT" = "ok" ]; then
  echo "✅ Container level securityContext has allowPrivilegeEscalation: false and readOnlyRootFilesystem: true"
  exit 0
else
  echo "❌ The container level securityContext should set allowPrivilegeEscalation: false and readOnlyRootFilesystem: true"
  exit 1
fi
