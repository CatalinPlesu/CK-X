#!/bin/bash

# Validate the current image is nginx:1.26 (rolled back via revision 2).

IMG=$(kubectl get deployment roll -n q04 -o jsonpath='{.spec.template.spec.containers[0].image}' 2> /dev/null)
if [ "$IMG" != "nginx:1.26" ]; then
    echo "Error: deployment roll runs '$IMG' - expected nginx:1.26 after the rollback to revision 2"
    exit 1
fi

echo "Success: deployment roll runs nginx:1.26"
exit 0
