#!/bin/bash
# Check tea-two: the prod overlay matches the live cluster (kubectl diff
# shows nothing)

DIR=/course/17/tea-two/prod
NS=tea-two

if [ ! -f "$DIR/kustomization.yaml" ]; then
  echo "❌ Prod overlay '$DIR/kustomization.yaml' not found"
  exit 1
fi

kubectl diff -n $NS -k "$DIR" > /dev/null 2>&1
RC=$?

if [ "$RC" = "0" ]; then
  echo "✅ tea-two: configuration diff shows nothing"
  exit 0
else
  echo "❌ tea-two: the prod overlay differs from the live Deployments. Re-apply it (kubectl diff -k, exit: $RC)"
  exit 1
fi
