#!/bin/bash
# Check tea-two: prod overlay sets 8 current replicas and the live
# Deployment matches

DIR=/course/17/tea-two/prod
NS=tea-two

if [ ! -f "$DIR/kustomization.yaml" ]; then
  echo "❌ Prod overlay '$DIR/kustomization.yaml' not found"
  exit 1
fi

FILE_OK=$(grep -A1 'name: current' "$DIR/kustomization.yaml" | grep -cE 'count:[[:space:]]*8([[:space:]]|$)')
LIVE=$(kubectl -n $NS get deploy current -o jsonpath='{.spec.replicas}' 2> /dev/null)
READY=$(kubectl -n $NS get deploy current -o jsonpath='{.status.readyReplicas}' 2> /dev/null)

if [ "$FILE_OK" -ge 1 ] && [ "$LIVE" = "8" ] && [ "$READY" = "8" ]; then
  echo "✅ tea-two: Deployment 'current' has 8 replicas (8/8 ready)"
  exit 0
else
  echo "❌ tea-two Deployment 'current' should have 8 replicas (overlay ok: $FILE_OK, live: '$LIVE'/'${READY:-0}' ready)"
  exit 1
fi
