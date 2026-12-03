#!/bin/bash
# Check that Service jupiter-crew-svc is of type NodePort

NS=jupiter
SVC=jupiter-crew-svc

TYPE=$(kubectl -n $NS get service $SVC -o jsonpath='{.spec.type}' 2> /dev/null)

if [ "$TYPE" = "NodePort" ]; then
  echo "✅ Service '$SVC' is of type 'NodePort'"
  exit 0
else
  echo "❌ Service '$SVC' should be of type 'NodePort' (got: '${TYPE:-not found}')"
  exit 1
fi
