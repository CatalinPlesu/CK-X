#!/bin/bash

# End-to-end: from the SEEDED probe-pod, the release must serve the v1 page
# after the rollback. Retried to give DNS and endpoints time to settle.

if ! kubectl get pod probe-pod -n q13 > /dev/null 2>&1; then
    echo "Error: seeded pod probe-pod is missing in namespace q13"
    exit 1
fi
if ! kubectl get service web-webchart -n q13 > /dev/null 2>&1; then
    echo "Error: Service 'web-webchart' does not exist in namespace q13"
    exit 1
fi

for i in $(seq 1 10); do
    BODY=$(kubectl exec probe-pod -n q13 -- wget -q -T 5 -O- http://web-webchart.q13.svc.cluster.local 2>/dev/null) || { sleep 3; continue; }
    if printf '%s' "$BODY" | grep -q 'shipwright-v1'; then
        echo "Success: the rollback is live - http://web-webchart.q13.svc.cluster.local serves 'shipwright-v1'"
        exit 0
    fi
    sleep 3
done

echo "Error: the service did not return 'shipwright-v1' (rollback not effective, or v1/v2 pages were not built as asked)"
exit 1
