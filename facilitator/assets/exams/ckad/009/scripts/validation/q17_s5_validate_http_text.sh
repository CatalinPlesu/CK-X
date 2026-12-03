#!/bin/bash
# Check that the test-init-container pod http response contains "check this out!"
# (port-forward is used because it works regardless of pod network routing)

NS=mars
DEPLOY=test-init-container
PORT=18018

kubectl -n $NS port-forward deployment/$DEPLOY $PORT:80 > /dev/null 2>&1 &
PF_PID=$!
sleep 3

RESPONSE=$(curl -s --max-time 5 http://localhost:$PORT 2> /dev/null)
kill $PF_PID 2> /dev/null
wait $PF_PID 2> /dev/null

if echo "$RESPONSE" | grep -q "check this out!"; then
  echo "✅ Pod http response contains 'check this out!'"
  exit 0
else
  echo "❌ Pod http response should contain 'check this out!' (got: '$RESPONSE')"
  exit 1
fi
