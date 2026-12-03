#!/bin/bash

# Validate an emptyDir volume exists
VOLUMES=$(kubectl get pod harvest-web -n harvest -o jsonpath='{.spec.volumes[*].emptyDir}' 2>/dev/null)
if [ -n "$VOLUMES" ] && [ "$VOLUMES" != " " ]; then
    echo "Success: emptyDir volume is present"
    exit 0
else
    echo "Error: no emptyDir volume found"
    exit 1
fi
