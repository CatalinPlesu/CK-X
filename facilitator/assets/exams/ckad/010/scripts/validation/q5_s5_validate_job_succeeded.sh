#!/bin/bash
# Check that at least one Job of CronJob aspen-beat in aspen has succeeded

NS=aspen

DONE=""
for i in $(seq 1 30); do
  DONE=$(kubectl -n $NS get jobs -o json 2> /dev/null | jq -r '[.items[] | select((.status.succeeded // 0) >= 1)] | length')
  [ "${DONE:-0}" -ge 1 ] 2> /dev/null && break
  sleep 5
done

if [ "${DONE:-0}" -ge 1 ] 2> /dev/null; then
  echo "✅ At least one Job has succeeded"
  exit 0
else
  echo "❌ No Job has succeeded yet (the CronJob runs every 2 minutes). Check the CronJob schedule and the Job template"
  exit 1
fi
