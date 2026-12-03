#!/bin/bash
# Check that Pods with other types (test, messenger) did NOT get the
# protected label

NS=oak

JSON=$(kubectl -n $NS get pod -l 'type in (test,messenger)' -o json 2> /dev/null)

TOTAL=$(echo "$JSON" | jq -r '.items | length' 2> /dev/null)
if [ -z "$TOTAL" ] || [ "$TOTAL" -lt 3 ]; then
  echo "❌ Expected at least 3 Pods with type test or messenger in namespace '$NS' (found: ${TOTAL:-0}). Did the setup Pods get deleted?"
  exit 1
fi

WRONG=$(echo "$JSON" | jq -r '[.items[] | select(.metadata.labels.protected == "true") | .metadata.name] | join(" ")')

if [ -z "$WRONG" ]; then
  echo "✅ Pods with type test or messenger do not carry the protected label"
  exit 0
else
  echo "❌ These Pods should NOT have the protected label: $WRONG"
  exit 1
fi
