#!/bin/bash
# Check that Service project-plt-6cc-svc in elm selects the Pod
# project-plt-6cc-api (every selector label must match the Pod labels)

NS=elm
SVC=project-plt-6cc-svc
POD=project-plt-6cc-api

SELECTOR=$(kubectl -n $NS get service $SVC -o json 2> /dev/null | jq -r '.spec.selector // {} | to_entries | map("\(.key)=\(.value)") | join("\n")')

if [ -z "$SELECTOR" ]; then
  echo "❌ Service '$SVC' has no selector"
  exit 1
fi

OK="yes"
while IFS= read -r pair; do
  [ -z "$pair" ] && continue
  KEY=${pair%%=*}
  VALUE=${pair#*=}
  GOT=$(kubectl -n $NS get pod $POD -o jsonpath="{.metadata.labels.$KEY}" 2> /dev/null)
  [ "$GOT" != "$VALUE" ] && OK="no"
done <<< "$SELECTOR"

if [ "$OK" = "yes" ]; then
  echo "✅ Service '$SVC' selector matches the Pod labels ($SELECTOR)"
  exit 0
else
  echo "❌ Service '$SVC' selector does not match the Pod labels (selector: $SELECTOR)"
  exit 1
fi
