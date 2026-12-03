#!/bin/bash
# Check that the rolled out walnut-app Pod serves the greeting text
# (port-forward is used because it works regardless of pod network routing)

NS=walnut
DEPLOY=walnut-app
PORT=18011

READY=""
for i in $(seq 1 20); do
  READY=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)
  [ "$READY" = "1" ] && break
  sleep 3
done

if [ "$READY" != "1" ]; then
  echo "❌ Deployment '$DEPLOY' has no ready Pod (got: '${READY:-0}')"
  exit 1
fi

kubectl -n $NS port-forward deployment/$DEPLOY $PORT:80 > /dev/null 2>&1 &
PF_PID=$!
sleep 3

RESPONSE=""
for i in $(seq 1 5); do
  RESPONSE=$(curl -s --max-time 5 http://localhost:$PORT 2> /dev/null)
  echo "$RESPONSE" | grep -q "Very well welcome to Team Cedar" && break
  sleep 2
done

kill $PF_PID 2> /dev/null
wait $PF_PID 2> /dev/null

if echo "$RESPONSE" | grep -q "Very well welcome to Team Cedar"; then
  echo "✅ The new Pod serves the greeting from the ConfigMap"
  exit 0
else
  echo "❌ The Pod should serve 'Very well welcome to Team Cedar' (got: '${RESPONSE:-no response}')"
  exit 1
fi
