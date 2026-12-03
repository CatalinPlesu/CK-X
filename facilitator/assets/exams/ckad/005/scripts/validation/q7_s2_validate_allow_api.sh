#!/bin/bash

# Validate allow-api: selects app=api, ingress from app=client on TCP 80

if ! kubectl get networkpolicy allow-api -n harbor > /dev/null 2>&1; then
    echo "Error: NetworkPolicy 'allow-api' missing in namespace 'harbor'"
    exit 1
fi

TARGET=$(kubectl get networkpolicy allow-api -n harbor -o jsonpath='{.spec.podSelector.matchLabels.app}' 2>/dev/null)
FROM=$(kubectl get networkpolicy allow-api -n harbor -o jsonpath='{.spec.ingress[*].from[*].podSelector.matchLabels.app}' 2>/dev/null)
PORTS=$(kubectl get networkpolicy allow-api -n harbor -o jsonpath='{.spec.ingress[*].ports[*].port}' 2>/dev/null)
PROTO=$(kubectl get networkpolicy allow-api -n harbor -o jsonpath='{.spec.ingress[*].ports[*].protocol}' 2>/dev/null)

# An omitted protocol defaults to TCP
PROTO_OK=0
if [ -z "$PROTO" ] || printf '%s' "$PROTO" | grep -qw TCP; then
    PROTO_OK=1
fi

if [ "$TARGET" = "api" ] \
    && printf '%s' "$FROM" | grep -qw client \
    && printf '%s' "$PORTS" | grep -qw 80 \
    && [ "$PROTO_OK" = "1" ]; then
    echo "Success: allow-api permits ingress from app=client to app=api on TCP 80"
    exit 0
else
    echo "Error: allow-api rule incorrect (target: $TARGET, from: $FROM, port: $PORTS, protocol: $PROTO)"
    exit 1
fi
