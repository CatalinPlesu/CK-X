#!/bin/bash

# Validate Q7 check 5: within ~90s two pods Ready and Service web has >= 2 endpoints

if ! kubectl get service web -n q07 > /dev/null 2>&1; then
    if ! kubectl kustomize /opt/course/7 > /dev/null 2>&1; then
        echo "Error: Service web not found in q07 - kubectl kustomize /opt/course/7 still fails, repair the kustomization first"
        exit 1
    fi
    echo "Error: Service web not found in namespace q07 - did you run kubectl apply -k /opt/course/7?"
    exit 1
fi

READY=0
for i in $(seq 1 45); do
    READY=$(kubectl get deployment web -n q07 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    READY=${READY:-0}
    [ "$READY" = "2" ] && break
    sleep 2
done

if [ "$READY" != "2" ]; then
    echo "Error: Deployment web has $READY ready replicas after 90s (expected 2)"
    exit 1
fi

IPS=$(kubectl get endpoints web -n q07 -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null)
COUNT=$(printf '%s' "$IPS" | wc -w)

if [ "$COUNT" -lt 2 ] 2>/dev/null; then
    # Fall back to EndpointSlices in case the Endpoints object is not populated
    COUNT=$(kubectl get endpointslices -n q07 -l kubernetes.io/service-name=web -o jsonpath='{range .items[*]}{range .endpoints[*]}{.conditions.ready}{" "}{end}{end}' 2>/dev/null | grep -o 'true' | wc -l)
fi

if [ "$COUNT" -ge 2 ] 2>/dev/null; then
    echo "Success: 2 pods Ready and Service web serves $COUNT ready endpoints"
    exit 0
fi

echo "Error: Service web has $COUNT ready endpoints (expected at least 2 - labels must bridge the selector to the pods)"
exit 1
