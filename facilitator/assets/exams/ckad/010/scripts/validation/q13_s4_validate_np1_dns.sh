#!/bin/bash
# Check that NetworkPolicy np1 in cedar allows DNS on port 53 UDP and TCP

NS=cedar
NP=np1

JSON=$(kubectl -n $NS get networkpolicy $NP -o json 2> /dev/null)

RESULT=$(echo "$JSON" | jq -r '
  ([.spec.egress[]?.ports[]? | select(.port==53 and .protocol=="UDP")] | length) >= 1 and
  ([.spec.egress[]?.ports[]? | select(.port==53 and .protocol=="TCP")] | length) >= 1')

if [ "$RESULT" = "true" ]; then
  echo "✅ NetworkPolicy '$NP' allows port 53 UDP and TCP for DNS"
  exit 0
else
  echo "❌ NetworkPolicy '$NP' should have egress ports allowing port 53 with protocol UDP and protocol TCP for DNS"
  exit 1
fi
