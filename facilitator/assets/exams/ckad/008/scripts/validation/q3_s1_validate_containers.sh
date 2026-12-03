#!/bin/bash

# Validate pod web has the three required containers with exact names/images.

if ! kubectl get pod web -n q03 > /dev/null 2>&1; then
    echo "Error: pod web does not exist in namespace q03"
    exit 1
fi

WEBIMG=$(kubectl get pod web -n q03 -o jsonpath='{.spec.containers[?(@.name=="web")].image}' 2> /dev/null)
INITIMG=$(kubectl get pod web -n q03 -o jsonpath='{.spec.initContainers[?(@.name=="init-html")].image}' 2> /dev/null)
LOGIMG=$(kubectl get pod web -n q03 -o jsonpath='{.spec.containers[?(@.name=="logger")].image}' 2> /dev/null)

if [ "$WEBIMG" != "nginx:1.27" ]; then
    echo "Error: container web must run nginx:1.27 (found: '$WEBIMG')"
    exit 1
fi
if [ "$INITIMG" != "busybox:1.36" ]; then
    echo "Error: init container init-html must run busybox:1.36 (found: '$INITIMG')"
    exit 1
fi
if [ "$LOGIMG" != "busybox:1.36" ]; then
    echo "Error: sidecar logger must run busybox:1.36 (found: '$LOGIMG')"
    exit 1
fi

echo "Success: pod web has web (nginx:1.27), init-html and logger (busybox:1.36)"
exit 0
