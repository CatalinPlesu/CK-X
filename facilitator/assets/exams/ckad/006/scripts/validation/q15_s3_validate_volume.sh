#!/bin/bash

# Validate the emptyDir volume log-vol is declared

if ! kubectl get pod log-adapter -n logadapter &> /dev/null; then
    echo "Error: pod 'log-adapter' does not exist in namespace logadapter"
    exit 1
fi

# jsonpath truthiness filter: volume names carrying an emptyDir source
EMPTY_VOLS=$(kubectl get pod log-adapter -n logadapter -o jsonpath='{.spec.volumes[?(@.emptyDir)].name}' 2>/dev/null)

# fallback: the rendered yaml lists 'emptyDir: {}' directly under the volume entry
if ! echo "$EMPTY_VOLS" | grep -qw 'log-vol'; then
    EMPTY_VOLS=$(kubectl get pod log-adapter -n logadapter -o yaml 2>/dev/null | grep -B1 'name: log-vol' | grep 'emptyDir' | grep -qw 'emptyDir' && echo log-vol)
fi

if echo "$EMPTY_VOLS" | grep -qw 'log-vol'; then
    echo "Success: emptyDir volume log-vol is declared"
    exit 0
else
    echo "Error: no emptyDir volume named 'log-vol' declared"
    exit 1
fi
