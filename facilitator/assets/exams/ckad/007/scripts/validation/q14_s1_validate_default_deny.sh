#!/bin/bash

# Validate a default-deny NetworkPolicy exists in q14: empty podSelector, no
# ingress rules, policyTypes includes Ingress. Egress is NOT graded: the cluster
# CNI (kindnet) cannot carry the required positive flows under egress deny.
# Any policy name is accepted.

FOUND=""
while IFS= read -r LINE; do
    [ -n "$LINE" ] || continue
    NAME=${LINE%%|*}
    REST=${LINE#*|}
    LABELS=${REST%%|*}
    REST=${REST#*|}
    EXPRS=${REST%%|*}
    REST=${REST#*|}
    INGRESS=${REST%%|*}
    TYPES=${REST#*|}
    if [ -z "$LABELS" ] && [ -z "$EXPRS" ] && [ -z "$INGRESS" ] \
        && printf '%s' "$TYPES" | grep -qw 'Ingress'; then
        FOUND="$NAME"
        break
    fi
done <<EOF
$(kubectl get networkpolicy -n q14 -o jsonpath='{range .items[*]}{.metadata.name}|{.spec.podSelector.matchLabels}|{.spec.podSelector.matchExpressions}|{.spec.ingress[*]}|{.spec.policyTypes}{"\n"}{end}' 2>/dev/null)
EOF

if [ -n "$FOUND" ]; then
    echo "Success: default-deny NetworkPolicy '$FOUND' selects all pods and denies all ingress"
    exit 0
else
    echo "Error: no NetworkPolicy in q14 denies all ingress (need an empty podSelector, no ingress rules, and policyTypes including Ingress)"
    exit 1
fi
