#!/bin/bash

# Positive flow: web -> api on TCP 8080 (probe via the api POD IP so DNS is not
# involved). Retried to give the policy controller time to propagate.
# Precondition: at least one NetworkPolicy must exist. With no policy at all the
# namespace is wide open and this flow passes on the seeded state alone.

NAMES=$(kubectl -n q14 get networkpolicy -o name 2>/dev/null)
if [ -z "$NAMES" ]; then
    echo "Error: no NetworkPolicy exists in q14 yet - create the default-deny and the allow rules first"
    exit 1
fi

API_IP=$(kubectl -n q14 get pod -l app=api -o jsonpath='{.items[0].status.podIP}' 2>/dev/null)
if [ -z "$API_IP" ]; then
    echo "Error: cannot read the api pod IP (is the api pod running?)"
    exit 1
fi

for i in $(seq 1 10); do
    if kubectl -n q14 exec deploy/web -- wget -q -T 3 -O- "http://${API_IP}:8080" > /dev/null 2>&1; then
        echo "Success: web can reach api on TCP 8080 (pod IP $API_IP)"
        exit 0
    fi
    sleep 3
done

echo "Error: web cannot reach api on port 8080 - the deny-all or the web->api allow rule is wrong"
exit 1
