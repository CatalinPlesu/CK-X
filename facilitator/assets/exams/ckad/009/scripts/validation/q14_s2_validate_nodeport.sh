#!/bin/bash
# Check that Service jupiter-crew-svc uses NodePort 30100 on port 8080

NS=jupiter
SVC=jupiter-crew-svc

NODEPORT=$(kubectl -n $NS get service $SVC -o jsonpath='{.spec.ports[0].nodePort}' 2> /dev/null)
PORT=$(kubectl -n $NS get service $SVC -o jsonpath='{.spec.ports[0].port}' 2> /dev/null)

if [ "$NODEPORT" = "30100" ] && [ "$PORT" = "8080" ]; then
  echo "✅ Service '$SVC' exposes port 8080 as NodePort 30100"
  exit 0
else
  echo "❌ Service '$SVC' should expose port 8080 as NodePort 30100 (got port: '${PORT:-not set}', nodePort: '${NODEPORT:-not set}')"
  exit 1
fi
