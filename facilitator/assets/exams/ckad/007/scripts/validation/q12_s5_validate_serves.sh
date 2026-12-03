#!/bin/bash

# End-to-end: from the SEEDED probe-pod, the Service path must return the
# builder-stage content. Retried to give DNS and endpoints time to settle.

if ! kubectl get pod probe-pod -n q12 > /dev/null 2>&1; then
    echo "Error: seeded pod probe-pod is missing in namespace q12"
    exit 1
fi
if ! kubectl get service app -n q12 > /dev/null 2>&1; then
    echo "Error: Service 'app' does not exist in namespace q12"
    exit 1
fi

for i in $(seq 1 10); do
    BODY=$(kubectl exec probe-pod -n q12 -- wget -q -T 5 -O- http://app.q12.svc.cluster.local 2>/dev/null) || { sleep 3; continue; }
    if printf '%s' "$BODY" | grep -q 'shipwright-q12'; then
        echo "Success: http://app.q12.svc.cluster.local serves 'shipwright-q12'"
        exit 0
    fi
    sleep 3
done

echo "Error: the service path did not return 'shipwright-q12' (check the Service port mapping to container port 8080 and the page content)"
exit 1
