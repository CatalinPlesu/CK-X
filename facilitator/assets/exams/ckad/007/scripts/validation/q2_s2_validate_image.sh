#!/bin/bash

# Validate the rescue rollback landed: pods Ready on nginx:1.26 and release values show image.tag 1.26

if ! helm status shop -n q02 > /dev/null 2>&1; then
    echo "Error: release shop not found in namespace q02"
    exit 1
fi

OK=0
VALUES_TAG=""; IMAGE=""; READY="0"; WRONG="0"
for i in $(seq 1 20); do
    VALUES_TAG=$(helm get values shop -n q02 2>/dev/null | grep -E '^[[:space:]]*tag:[[:space:]]*"?1\.26"?[[:space:]]*$')
    IMAGE=$(kubectl get deployment shop-shop -n q02 -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
    READY=$(kubectl get deployment shop-shop -n q02 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    READY=${READY:-0}
    POD_LINES=$(kubectl get pods -n q02 -l app=shop-shop \
        -o jsonpath='{range .items[*]}{.metadata.deletionTimestamp}{"|"}{.status.phase}{"|"}{.spec.containers[0].image}{"\n"}{end}' 2>/dev/null)
    WRONG=$(printf '%s\n' "$POD_LINES" | awk -F'|' '$1=="" && $2=="Running" && $3!="nginx:1.26"' | wc -l)
    if [ -n "$VALUES_TAG" ] && [ "$IMAGE" = "nginx:1.26" ] && [ "$READY" = "2" ] && [ "$WRONG" -eq 0 ] 2>/dev/null; then
        OK=1
        break
    fi
    sleep 3
done

if [ "$OK" -eq 1 ]; then
    echo "Success: all pods are Ready on nginx:1.26 and the release values show image.tag 1.26"
    exit 0
fi
echo "Error: expected 2 ready pods on nginx:1.26 with image.tag 1.26 in the release values (deployment image: $IMAGE, ready: $READY, running pods on a wrong image: $WRONG)"
exit 1
