#!/bin/bash
# Check that NetworkPolicy np1 exists in cedar, selects the frontend Pods and
# controls Egress

NS=cedar
NP=np1

JSON=$(kubectl -n $NS get networkpolicy $NP -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ NetworkPolicy '$NP' not found in namespace '$NS'"
  exit 1
fi

RESULT=$(echo "$JSON" | jq -r '
  .spec.podSelector.matchLabels.id == "frontend" and
  ([.spec.policyTypes[]? | select(.=="Egress")] | length) >= 1')

if [ "$RESULT" = "true" ]; then
  echo "✅ NetworkPolicy '$NP' selects Pods with label id=frontend and restricts Egress"
  exit 0
else
  echo "❌ NetworkPolicy '$NP' should select Pods with label id: frontend and set policyTypes Egress"
  exit 1
fi
