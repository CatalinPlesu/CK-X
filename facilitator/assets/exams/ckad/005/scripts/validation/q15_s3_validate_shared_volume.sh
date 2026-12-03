#!/bin/bash

# Validate the shared emptyDir volume log-vol is declared
VOL=$(kubectl get pod skiff-processor -n skiff -o jsonpath='{.spec.volumes[?(@.name=="log-vol")].emptyDir}' 2>/dev/null)
if [ -n "$VOL" ] && [ "$VOL" != " " ]; then
    echo "Success: pod declares the shared emptyDir volume 'log-vol'"
    exit 0
else
    echo "Error: no emptyDir volume named 'log-vol' found"
    exit 1
fi
