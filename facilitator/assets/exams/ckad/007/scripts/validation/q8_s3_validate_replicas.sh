#!/bin/bash

# Validate Q8 check 3: cluster Deployment legacy-webchart has 4 replicas,
# ready within ~120s

if ! kubectl kustomize /opt/course/8 > /dev/null 2>&1; then
    echo "Error: kubectl kustomize /opt/course/8 fails - the kustomization or base/all.yaml is broken, fix the render before the cluster checks"
    exit 1
fi

if ! kubectl get deployment legacy-webchart -n q08 > /dev/null 2>&1; then
    echo "Error: Deployment legacy-webchart not found in namespace q08 - did you run kubectl apply -k /opt/course/8?"
    exit 1
fi

REP=$(kubectl get deployment legacy-webchart -n q08 -o jsonpath='{.spec.replicas}' 2>/dev/null)
if [ "$REP" != "4" ]; then
    echo "Error: legacy-webchart spec.replicas='$REP' (expected 4 - the replicas transformer must target 'legacy-webchart')"
    exit 1
fi

READY=0
for i in $(seq 1 60); do
    READY=$(kubectl get deployment legacy-webchart -n q08 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    READY=${READY:-0}
    [ "$READY" = "4" ] && break
    sleep 2
done

if [ "$READY" = "4" ]; then
    echo "Success: Deployment legacy-webchart has 4 replicas and 4 ready pods"
    exit 0
fi

echo "Error: legacy-webchart has $READY ready replicas after 120s (expected 4)"
exit 1
