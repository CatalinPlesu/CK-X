#!/bin/bash

# Validate secure-worker is Running AND Ready (the crash loop is fixed)

if ! kubectl get pod secure-worker -n secfix &> /dev/null; then
    echo "Error: Pod 'secure-worker' does not exist in namespace secfix"
    exit 1
fi

PHASE=$(kubectl get pod secure-worker -n secfix -o jsonpath='{.status.phase}' 2>/dev/null)
READY=$(kubectl get pod secure-worker -n secfix -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null)

if [ "$PHASE" = "Running" ] && [ "$READY" = "true" ]; then
    echo "Success: secure-worker is Running and Ready"
    exit 0
else
    echo "Error: secure-worker phase='$PHASE' ready='$READY' (still crash looping?)"
    exit 1
fi
