#!/bin/bash
# Check that all Pods with label type worker or runner carry protected=true

NS=oak

JSON=$(kubectl -n $NS get pod -l 'type in (worker,runner)' -o json 2> /dev/null)

TOTAL=$(echo "$JSON" | jq -r '.items | length' 2> /dev/null)
if [ -z "$TOTAL" ] || [ "$TOTAL" -lt 13 ]; then
  echo "❌ Expected at least 13 Pods with type worker or runner in namespace '$NS' (found: ${TOTAL:-0}). Did the setup Pods get deleted?"
  exit 1
fi

MISSING=$(echo "$JSON" | jq -r '[.items[] | select(.metadata.labels.protected != "true") | .metadata.name] | join(" ")')

if [ -z "$MISSING" ]; then
  echo "✅ All $TOTAL Pods with type worker or runner have label protected=true"
  exit 0
else
  echo "❌ These Pods with type worker or runner are missing label protected=true: $MISSING"
  exit 1
fi
