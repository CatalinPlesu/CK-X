#!/bin/bash

# Validate DNS egress stays allowed for app=api (port 53).

POLICY_JSON=$(kubectl get networkpolicy api-deny -n q17 -o json 2> /dev/null)
ALLPOLS=$(kubectl get networkpolicies -n q17 -o name 2> /dev/null)

HAS53=0
for p in $ALLPOLS; do
    if kubectl get "$p" -n q17 -o json 2> /dev/null | grep -q '"port":53'; then
        HAS53=1
    fi
done

if [ "${HAS53}" -eq 0 ]; then
    echo "Error: no NetworkPolicy in q17 allows DNS egress (UDP/TCP 53 to kube-dns) - api-deny blocks it all"
    exit 1
fi

echo "Success: DNS egress (port 53) is allowed by policy"
exit 0
