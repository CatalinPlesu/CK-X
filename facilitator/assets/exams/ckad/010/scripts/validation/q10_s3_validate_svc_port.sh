#!/bin/bash
# Check that Service project-plt-6cc-svc in elm exposes port 3333 to
# targetPort 80

NS=elm
SVC=project-plt-6cc-svc

JSON=$(kubectl -n $NS get service $SVC -o json 2> /dev/null)

RESULT=$(echo "$JSON" | jq -r '
  ([.spec.ports[]? | select(.port==3333)] | length) >= 1 and
  ([.spec.ports[]? | select(.port==3333)] | .[0].targetPort == 80)')

if [ "$RESULT" = "true" ]; then
  echo "✅ Service '$SVC' exposes port 3333 to targetPort 80"
  exit 0
else
  echo "❌ Service '$SVC' should expose port 3333 to container port 80"
  exit 1
fi
