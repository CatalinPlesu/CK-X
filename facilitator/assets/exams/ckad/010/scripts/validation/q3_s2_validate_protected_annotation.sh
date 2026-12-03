#!/bin/bash
# Check that all Pods with label protected=true carry the annotation
# protected: do not delete this pod

NS=oak

JSON=$(kubectl -n $NS get pod -l protected=true -o json 2> /dev/null)

TOTAL=$(echo "$JSON" | jq -r '.items | length' 2> /dev/null)
if [ -z "$TOTAL" ] || [ "$TOTAL" -lt 13 ]; then
  echo "❌ Expected at least 13 Pods with label protected=true in namespace '$NS' (found: ${TOTAL:-0}). Were the labels set first?"
  exit 1
fi

MISSING=$(echo "$JSON" | jq -r '[.items[] | select(.metadata.annotations.protected != "do not delete this pod") | .metadata.name] | join(" ")')

if [ -z "$MISSING" ]; then
  echo "✅ All $TOTAL protected Pods carry the annotation 'protected: do not delete this pod'"
  exit 0
else
  echo "❌ These Pods with protected=true are missing the annotation 'protected: do not delete this pod': $MISSING"
  exit 1
fi
