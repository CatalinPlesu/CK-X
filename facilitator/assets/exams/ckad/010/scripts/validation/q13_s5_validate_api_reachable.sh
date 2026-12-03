#!/bin/bash
# Check that a frontend Pod can still reach the api Service on port 2222

NS=cedar

POD=$(kubectl -n $NS get pod -l id=frontend -o jsonpath='{.items[0].metadata.name}' 2> /dev/null)

if [ -z "$POD" ]; then
  echo "❌ No frontend Pod found in namespace '$NS'"
  exit 1
fi

RESPONSE=""
for i in $(seq 1 5); do
  RESPONSE=$(kubectl -n $NS exec $POD -- wget -qO- -T 5 http://api:2222 2> /dev/null)
  echo "$RESPONSE" | grep -qi "it works" && break
  sleep 3
done

if echo "$RESPONSE" | grep -qi "it works"; then
  echo "✅ Frontend Pod '$POD' can still reach api:2222"
  exit 0
else
  echo "❌ Frontend Pod '$POD' could not reach api:2222. The NetworkPolicy should still allow traffic to the api Pods"
  exit 1
fi
