#!/bin/bash

# Validate the effective cluster state: 2 ready pods on nginx:1.25 with annotation
# team=platform, container cpu limit 200m and env FEATURE_X=on

if ! kubectl get deployment api-webchart -n q03 > /dev/null 2>&1; then
    echo "Error: deployment api-webchart not found in q03 - was release api upgraded?"
    exit 1
fi

OK=0
IMAGE=""; SPEC="0"; READY="0"; ANNOT=""; CPU=""; ENVX=""
for i in $(seq 1 20); do
    IMAGE=$(kubectl get deployment api-webchart -n q03 -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
    SPEC=$(kubectl get deployment api-webchart -n q03 -o jsonpath='{.spec.replicas}' 2>/dev/null)
    READY=$(kubectl get deployment api-webchart -n q03 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    READY=${READY:-0}
    ANNOT=$(kubectl get deployment api-webchart -n q03 -o jsonpath='{.spec.template.metadata.annotations.team}' 2>/dev/null)
    CPU=$(kubectl get deployment api-webchart -n q03 -o jsonpath='{.spec.template.spec.containers[0].resources.limits.cpu}' 2>/dev/null)
    ENVX=$(kubectl get deployment api-webchart -n q03 -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="FEATURE_X")].value}' 2>/dev/null)
    if [ "$IMAGE" = "nginx:1.25" ] && [ "$SPEC" = "2" ] && [ "$READY" = "2" ] \
        && [ "$ANNOT" = "platform" ] && [ "$CPU" = "200m" ] && [ "$ENVX" = "on" ]; then
        OK=1
        break
    fi
    sleep 3
done

if [ "$OK" -eq 1 ]; then
    echo "Success: 2 ready pods on nginx:1.25 with annotation team=platform, cpu limit 200m and env FEATURE_X=on"
    exit 0
fi
echo "Error: effective state mismatch (image: $IMAGE, replicas: $SPEC/$READY, pod annotation team: $ANNOT, limits.cpu: $CPU, env FEATURE_X: $ENVX)"
exit 1
