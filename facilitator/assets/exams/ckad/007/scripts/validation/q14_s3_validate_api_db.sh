#!/bin/bash

# Positive flow: api -> db on TCP 5432 (probe via the db POD IP so DNS is not
# involved). db answers HTTP on 5432, so wget proves the TCP flow. Retried.
# Precondition: at least one NetworkPolicy must exist. With no policy at all the
# namespace is wide open and this flow passes on the seeded state alone.

NAMES=$(kubectl -n q14 get networkpolicy -o name 2>/dev/null)
if [ -z "$NAMES" ]; then
    echo "Error: no NetworkPolicy exists in q14 yet - create the default-deny and the allow rules first"
    exit 1
fi

DB_IP=$(kubectl -n q14 get pod -l app=db -o jsonpath='{.items[0].status.podIP}' 2>/dev/null)
if [ -z "$DB_IP" ]; then
    echo "Error: cannot read the db pod IP (is the db pod running?)"
    exit 1
fi

for i in $(seq 1 10); do
    if kubectl -n q14 exec deploy/api -- wget -q -T 3 -O- "http://${DB_IP}:5432" > /dev/null 2>&1; then
        echo "Success: api can reach db on TCP 5432 (pod IP $DB_IP)"
        exit 0
    fi
    sleep 3
done

echo "Error: api cannot reach db on port 5432 - the api->db allow rule is wrong"
exit 1
