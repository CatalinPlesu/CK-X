#!/bin/bash

# End-to-end negative flow: net-other must NOT reach api-svc
# Any non-zero wget exit counts as blocked. Retried to give the
# NetworkPolicy controller time to propagate.

if ! kubectl get networkpolicy deny-all -n harbor > /dev/null 2>&1; then
    echo "Error: NetworkPolicy 'deny-all' missing in namespace 'harbor'"
    exit 1
fi
if ! kubectl get networkpolicy allow-api -n harbor > /dev/null 2>&1; then
    echo "Error: NetworkPolicy 'allow-api' missing in namespace 'harbor'"
    exit 1
fi

for i in 1 2 3; do
    if ! kubectl exec -n harbor deploy/net-other -- wget -q -O- -T 5 http://api-svc > /dev/null 2>&1; then
        echo "Success: net-other cannot reach api-svc (ingress blocked)"
        exit 0
    fi
    sleep 3
done

echo "Error: net-other can still reach api-svc - the policies do not isolate the namespace"
exit 1
