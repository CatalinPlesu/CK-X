#!/bin/bash
# Check tea-one: the Kustomize configuration matches the live cluster
# (kubectl diff shows nothing)

DIR=/course/17/tea-one
NS=tea-one

if [ ! -f "$DIR/deployment-current.yaml" ] || [ ! -f "$DIR/deployment-canary.yaml" ]; then
  echo "❌ Kustomize files under '$DIR' not found"
  exit 1
fi

kubectl diff -n $NS -f "$DIR/deployment-current.yaml" -f "$DIR/deployment-canary.yaml" > /dev/null 2>&1
RC=$?

if [ "$RC" = "0" ]; then
  echo "✅ tea-one: configuration diff shows nothing"
  exit 0
else
  echo "❌ tea-one: the YAML files differ from the live Deployments. Re-apply them (kubectl diff exit: $RC)"
  exit 1
fi
