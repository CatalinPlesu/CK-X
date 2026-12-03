#!/bin/bash

# Validate 2 replicas are Running on image nginx:1.26 (the --set image.tag=1.26 override landed)

if ! kubectl get deployment blog-webchart -n q01 > /dev/null 2>&1; then
    echo "Error: deployment blog-webchart not found in q01 - was release blog installed?"
    exit 1
fi

OK=0
IMAGE=""; SPEC="0"; READY="0"; WRONG="0"
for i in $(seq 1 15); do
    IMAGE=$(kubectl get deployment blog-webchart -n q01 -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
    SPEC=$(kubectl get deployment blog-webchart -n q01 -o jsonpath='{.spec.replicas}' 2>/dev/null)
    READY=$(kubectl get deployment blog-webchart -n q01 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    READY=${READY:-0}
    POD_LINES=$(kubectl get pods -n q01 -l app=blog-webchart \
        -o jsonpath='{range .items[*]}{.metadata.deletionTimestamp}{"|"}{.status.phase}{"|"}{.spec.containers[0].image}{"\n"}{end}' 2>/dev/null)
    WRONG=$(printf '%s\n' "$POD_LINES" | awk -F'|' '$1=="" && $2=="Running" && $3!="nginx:1.26"' | wc -l)
    if [ "$IMAGE" = "nginx:1.26" ] && [ "$SPEC" = "2" ] && [ "$READY" = "2" ] && [ "$WRONG" -eq 0 ] 2>/dev/null; then
        OK=1
        break
    fi
    sleep 3
done

if [ "$OK" -eq 1 ]; then
    echo "Success: 2 replicas are Running on image nginx:1.26"
    exit 0
fi
echo "Error: expected 2 ready replicas on nginx:1.26 (deployment image: $IMAGE, spec replicas: $SPEC, ready: $READY, running pods on a wrong image: $WRONG)"
exit 1
