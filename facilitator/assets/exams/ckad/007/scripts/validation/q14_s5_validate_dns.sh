#!/bin/bash

# DNS: web must resolve api.q14.svc.cluster.local. busybox 1.36 nslookup exits
# non-zero when the AAAA query returns NXDOMAIN even though the A answer is in
# the output, so success = exit 0 OR an Address answer line other than the
# DNS server itself. Retried (UDP can drop once under policy churn).
# Precondition: at least one NetworkPolicy must exist - the DNS allow only
# matters once the deny-all the candidate created is in place.

NAMES=$(kubectl -n q14 get networkpolicy -o name 2>/dev/null)
if [ -z "$NAMES" ]; then
    echo "Error: no NetworkPolicy exists in q14 yet - create the default-deny and the DNS allow first"
    exit 1
fi

for i in $(seq 1 10); do
    OUT=$(kubectl -n q14 exec deploy/web -- nslookup -timeout=3 api.q14.svc.cluster.local 2>/dev/null) || true
    if printf '%s' "$OUT" | grep -E '^Address' | grep -v ':53' | grep -q '[0-9]'; then
        echo "Success: web resolves api.q14.svc.cluster.local"
        exit 0
    fi
    sleep 3
done

echo "Error: web cannot resolve api.q14.svc.cluster.local - the DNS allow (UDP/TCP 53 from kube-system) is missing or wrong"
exit 1
