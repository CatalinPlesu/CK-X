#!/bin/bash

# Validate shop pods are Ready on nginx:1.25 again.

sleep 15

if ! kubectl -n q19 wait --for=condition=available deployment/shop-shop --timeout=120s > /dev/null 2>&1; then
    kubectl get pods -n q19 2> /dev/null
    echo "Error: shop pods are not Ready - roll back the release"
    exit 1
fi

IMG=$(kubectl get deployment shop-shop -n q19 -o jsonpath='{.spec.template.spec.containers[0].image}' 2> /dev/null)
if [ "$IMG" != "nginx:1.25" ]; then
    echo "Error: shop runs '$IMG', expected nginx:1.25 after the rollback"
    exit 1
fi

echo "Success: shop is Ready on nginx:1.25"
exit 0
