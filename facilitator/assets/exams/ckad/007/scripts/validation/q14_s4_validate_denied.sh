#!/bin/bash

# Negative flows: web -> db:5432 AND other -> api:8080 must stay BLOCKED.
# Gates on the positive flows first: if those are broken the failure cause is
# the allow rules, not the isolation.

API_IP=$(kubectl -n q14 get pod -l app=api -o jsonpath='{.items[0].status.podIP}' 2>/dev/null)
DB_IP=$(kubectl -n q14 get pod -l app=db -o jsonpath='{.items[0].status.podIP}' 2>/dev/null)
if [ -z "$API_IP" ] || [ -z "$DB_IP" ]; then
    echo "Error: cannot read pod IPs for api/db (both pods must be running)"
    exit 1
fi

# Gate 1: web -> api must work, otherwise isolation is not what is broken
GATE_OK=0
for i in 1 2 3; do
    kubectl -n q14 exec deploy/web -- wget -q -T 3 -O- "http://${API_IP}:8080" > /dev/null 2>&1 && GATE_OK=1 && break
    sleep 3
done
if [ "$GATE_OK" != "1" ]; then
    echo "Error: web -> api (positive flow) is broken; fix the web->api allow before grading isolation"
    exit 1
fi

# Gate 2: api -> db must work
GATE_OK=0
for i in 1 2 3; do
    kubectl -n q14 exec deploy/api -- wget -q -T 3 -O- "http://${DB_IP}:5432" > /dev/null 2>&1 && GATE_OK=1 && break
    sleep 3
done
if [ "$GATE_OK" != "1" ]; then
    echo "Error: api -> db (positive flow) is broken; fix the api->db allow before grading isolation"
    exit 1
fi

# Negative 1: web -> db must fail on EVERY attempt
for i in 1 2 3; do
    if kubectl -n q14 exec deploy/web -- wget -q -T 3 -O- "http://${DB_IP}:5432" > /dev/null 2>&1; then
        echo "Error: web can still reach db on 5432 - the default-deny does not isolate web from db"
        exit 1
    fi
    sleep 3
done

# Negative 2: other -> api must fail on EVERY attempt
for i in 1 2 3; do
    if kubectl -n q14 exec deploy/other -- wget -q -T 3 -O- "http://${API_IP}:8080" > /dev/null 2>&1; then
        echo "Error: other can still reach api on 8080 - the default-deny does not isolate other from api"
        exit 1
    fi
    sleep 3
done

echo "Success: web->db and other->api are both blocked (isolation proven)"
exit 0
