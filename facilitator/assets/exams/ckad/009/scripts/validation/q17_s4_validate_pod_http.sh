#!/bin/bash
# Check that the test-init-container pod responds via http
# (port-forward is used because it works regardless of pod network routing)

NS=mars
DEPLOY=test-init-container
PORT=18017

kubectl -n $NS port-forward deployment/$DEPLOY $PORT:80 > /dev/null 2>&1 &
PF_PID=$!
sleep 3

RESPONSE=$(curl -s --max-time 5 http://localhost:$PORT 2> /dev/null)
kill $PF_PID 2> /dev/null
wait $PF_PID 2> /dev/null

if [ -n "$RESPONSE" ]; then
  echo "✅ Pod responds via http"
  exit 0
else
  echo "❌ Pod did not respond via http"
  exit 1
fi
