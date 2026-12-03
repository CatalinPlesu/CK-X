#!/bin/bash

# Validate the CRD identity (cluster-scoped: NO -n flag here)
if ! kubectl get crd widgets.q16.example.com &> /dev/null; then
    echo "Error: CRD 'widgets.q16.example.com' is not applied (not found)"
    exit 1
fi

GROUP=$(kubectl get crd widgets.q16.example.com -o jsonpath='{.spec.group}' 2>/dev/null)
KIND=$(kubectl get crd widgets.q16.example.com -o jsonpath='{.spec.names.kind}' 2>/dev/null)
SCOPE=$(kubectl get crd widgets.q16.example.com -o jsonpath='{.spec.scope}' 2>/dev/null)

if [ "$GROUP" = "q16.example.com" ] && [ "$KIND" = "Widget" ] && [ "$SCOPE" = "Namespaced" ]; then
    echo "Success: CRD widgets.q16.example.com has group q16.example.com, kind Widget, scope Namespaced"
    exit 0
else
    echo "Error: CRD identity wrong - group '$GROUP' (want q16.example.com), kind '$KIND' (want Widget), scope '$SCOPE' (want Namespaced)"
    exit 1
fi
