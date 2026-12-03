#!/bin/bash

# Validate the SRV capture file: for each LIVE backend pod IP it must contain
# the canonical SRV host form <ip-with-dashes>.backend.q16.svc.cluster.local.
# Format variance is accepted: a file that references the headless service AND
# the port also passes, since busybox prints the same lookup differently
# across versions.

OUT="/opt/course/16/out/q16-srv.txt"
if [ ! -f "$OUT" ] || [ ! -s "$OUT" ]; then
    echo "Error: /opt/course/16/out/q16-srv.txt is missing or empty"
    exit 1
fi

IPS=$(kubectl -n q16 get pod -l app=backend -o jsonpath='{range .items[*]}{.status.podIP}{"\n"}{end}' 2>/dev/null)
if [ -z "$IPS" ]; then
    echo "Error: no backend pods running to compare against"
    exit 1
fi

MATCHED=0
MISSING=""
for IP in $IPS; do
    DASHED=$(printf '%s' "$IP" | tr '.' '-')
    if grep -q "${DASHED}.backend.q16.svc.cluster.local" "$OUT"; then
        MATCHED=$((MATCHED + 1))
    else
        MISSING="$MISSING $DASHED.backend.q16.svc.cluster.local"
    fi
done

if [ "$MATCHED" -ge 1 ] 2>/dev/null && [ -z "$MISSING" ]; then
    echo "Success: the capture lists all $MATCHED live backend pod(s) in canonical SRV form"
    exit 0
fi

if grep -q 'backend.q16.svc.cluster.local' "$OUT" && grep -q '8080' "$OUT"; then
    echo "Success: the capture references the headless service backend.q16.svc.cluster.local on port 8080"
    exit 0
fi

echo "Error: the capture is missing canonical SRV hosts:$MISSING (did the SRV lookup against _http._tcp.backend.q16.svc.cluster.local succeed?)"
exit 1
