#!/bin/bash
# Check that Deployment cleaner in fir rolled out with the sidecar: both
# containers ready on every Pod

NS=fir
DEPLOY=cleaner

OK=""
for i in $(seq 1 25); do
  READY=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)
  if [ "$READY" = "2" ]; then
    ALL_OK=$(kubectl -n $NS get pod -l id=cleaner -o json 2> /dev/null | jq -r '
      [.items[] | select((.status.containerStatuses | length) == 2 and
        ([.status.containerStatuses[] | select(.ready)] | length) == 2)] | length')
    TOTAL=$(kubectl -n $NS get pod -l id=cleaner -o json 2> /dev/null | jq -r '.items | length')
    if [ "$ALL_OK" = "$TOTAL" ] && [ "$TOTAL" -ge 2 ]; then
      OK="yes"
      break
    fi
  fi
  sleep 3
done

if [ "$OK" = "yes" ]; then
  echo "✅ Deployment '$DEPLOY' rolled out, all Pods run 2/2 containers"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should roll out with all Pods running 2/2 containers (main + sidecar)"
  exit 1
fi
