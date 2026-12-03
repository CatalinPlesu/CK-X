#!/bin/bash
# Check that CronJob aspen-beat exists in aspen with schedule */2 * * * *

NS=aspen
CJ=aspen-beat

SCHEDULE=$(kubectl -n $NS get cronjob $CJ -o jsonpath='{.spec.schedule}' 2> /dev/null)

if [ "$SCHEDULE" = "*/2 * * * *" ]; then
  echo "✅ CronJob '$CJ' exists with schedule '*/2 * * * *'"
  exit 0
else
  echo "❌ CronJob '$CJ' should exist in namespace '$NS' with schedule '*/2 * * * *' (got: '${SCHEDULE:-not found}')"
  exit 1
fi
