#!/bin/bash
# Check tea-one: Deployment current scaled to 4 replicas (file and live)

DIR=/course/17/tea-one
NS=tea-one

if [ ! -f "$DIR/deployment-current.yaml" ]; then
  echo "❌ File '$DIR/deployment-current.yaml' not found"
  exit 1
fi

FILE_OK=$(grep -cE 'replicas:[[:space:]]*4([[:space:]]|$)' "$DIR/deployment-current.yaml")
LIVE=$(kubectl -n $NS get deploy current -o jsonpath='{.spec.replicas}' 2> /dev/null)
READY=$(kubectl -n $NS get deploy current -o jsonpath='{.status.readyReplicas}' 2> /dev/null)

if [ "$FILE_OK" -ge 1 ] && [ "$LIVE" = "4" ] && [ "$READY" = "4" ]; then
  echo "✅ tea-one: Deployment 'current' has 4 replicas (4/4 ready)"
  exit 0
else
  echo "❌ tea-one Deployment 'current' should have 4 replicas (file ok: $FILE_OK, live: '$LIVE'/'${READY:-0}' ready)"
  exit 1
fi
