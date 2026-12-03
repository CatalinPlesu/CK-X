#!/bin/bash

# Validate the allow-frontend policy: targets app=backend, allows role=frontend on TCP 8080

NP=allow-frontend

if ! kubectl get networkpolicy $NP -n netpol-ns &> /dev/null; then
    echo "Error: NetworkPolicy '$NP' does not exist in namespace netpol-ns"
    exit 1
fi

TARGET=$(kubectl get networkpolicy $NP -n netpol-ns -o jsonpath='{.spec.podSelector.matchLabels.app}' 2>/dev/null)
FROM_LABEL=$(kubectl get networkpolicy $NP -n netpol-ns -o jsonpath='{.spec.ingress[*].from[*].podSelector.matchLabels.role}' 2>/dev/null)
FROM_EXPR=$(kubectl get networkpolicy $NP -n netpol-ns -o jsonpath='{.spec.ingress[*].from[*].podSelector.matchExpressions[*].values[*]}' 2>/dev/null)
PORTS=$(kubectl get networkpolicy $NP -n netpol-ns -o jsonpath='{.spec.ingress[*].ports[*].port}' 2>/dev/null)
PROTOCOLS=$(kubectl get networkpolicy $NP -n netpol-ns -o jsonpath='{.spec.ingress[*].ports[*].protocol}' 2>/dev/null)

FROM_OK=0
if printf '%s\n' "$FROM_LABEL" | grep -q 'frontend' || printf '%s\n' "$FROM_EXPR" | grep -q 'frontend'; then
    FROM_OK=1
fi

PORT_OK=0
if printf '%s\n' "$PORTS" | grep -qw 8080; then
    PORT_OK=1
fi

PROTO_OK=0
if [ -z "$PROTOCOLS" ] || printf '%s\n' "$PROTOCOLS" | grep -qw TCP; then
    PROTO_OK=1
fi

if [ "$TARGET" = "backend" ] && [ "$FROM_OK" -eq 1 ] && [ "$PORT_OK" -eq 1 ] && [ "$PROTO_OK" -eq 1 ]; then
    echo "Success: allow-frontend permits role=frontend to app=backend on TCP 8080"
    exit 0
else
    echo "Error: allow-frontend is wrong (target='$TARGET' from='$FROM_LABEL$FROM_EXPR' ports='$PORTS' protocols='$PROTOCOLS')"
    exit 1
fi
