#!/bin/bash
# Check tea-two: prod overlay sets 2 canary replicas and the live Deployment
# matches

DIR=/course/17/tea-two/prod
NS=tea-two

if [ ! -f "$DIR/kustomization.yaml" ]; then
  echo "❌ Prod overlay '$DIR/kustomization.yaml' not found"
  exit 1
fi

FILE_OK=$(grep -A1 'name: canary' "$DIR/kustomization.yaml" | grep -cE 'count:[[:space:]]*2([[:space:]]|$)')
LIVE=$(kubectl -n $NS get deploy canary -o jsonpath='{.spec.replicas}' 2> /dev/null)
READY=$(kubectl -n $NS get deploy canary -o jsonpath='{.status.readyReplicas}' 2> /dev/null)

if [ "$FILE_OK" -ge 1 ] && [ "$LIVE" = "2" ] && [ "$READY" = "2" ]; then
  echo "✅ tea-two: Deployment 'canary' has 2 replicas (2/2 ready)"
  exit 0
else
  echo "❌ tea-two Deployment 'canary' should have 2 replicas (overlay ok: $FILE_OK, live: '$LIVE'/'${READY:-0}' ready)"
  exit 1
fi
