#!/bin/bash
# Check that Service project-plt-6cc-svc in elm exists with type ClusterIP

NS=elm
SVC=project-plt-6cc-svc

JSON=$(kubectl -n $NS get service $SVC -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Service '$SVC' not found in namespace '$NS'"
  exit 1
fi

TYPE=$(echo "$JSON" | jq -r '.spec.type')

if [ "$TYPE" = "ClusterIP" ]; then
  echo "✅ Service '$SVC' exists with type ClusterIP"
  exit 0
else
  echo "❌ Service '$SVC' should be of type ClusterIP (got: '$TYPE')"
  exit 1
fi
