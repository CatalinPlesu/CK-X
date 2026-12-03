#!/bin/bash
# Check tea-one: Deployment canary scaled to 0 replicas (file and live)

DIR=/course/17/tea-one
NS=tea-one

if [ ! -f "$DIR/deployment-canary.yaml" ]; then
  echo "❌ File '$DIR/deployment-canary.yaml' not found"
  exit 1
fi

FILE_OK=$(grep -cE 'replicas:[[:space:]]*0([[:space:]]|$)' "$DIR/deployment-canary.yaml")
LIVE=$(kubectl -n $NS get deploy canary -o jsonpath='{.spec.replicas}' 2> /dev/null)

if [ "$FILE_OK" -ge 1 ] && [ "$LIVE" = "0" ]; then
  echo "✅ tea-one: Deployment 'canary' has 0 replicas"
  exit 0
else
  echo "❌ tea-one Deployment 'canary' should have 0 replicas (file ok: $FILE_OK, live: '$LIVE')"
  exit 1
fi
