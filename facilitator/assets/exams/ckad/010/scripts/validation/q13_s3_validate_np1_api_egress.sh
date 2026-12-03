#!/bin/bash
# Check that NetworkPolicy np1 in cedar allows egress to the api Pods

NS=cedar
NP=np1

JSON=$(kubectl -n $NS get networkpolicy $NP -o json 2> /dev/null)

RESULT=$(echo "$JSON" | jq -r '
  [.spec.egress[]? | select((.to // []) | any(.podSelector.matchLabels.id == "api"))] | length >= 1')

if [ "$RESULT" = "true" ]; then
  echo "✅ NetworkPolicy '$NP' has an egress rule allowing traffic to Pods with label id=api"
  exit 0
else
  echo "❌ NetworkPolicy '$NP' should have an egress rule with a podSelector allowing Pods with label id: api"
  exit 1
fi
