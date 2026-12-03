#!/bin/bash

# Validate runAsNonRoot and runAsUser
NONROOT=$(kubectl get pod jewel-pod -n jewel -o jsonpath='{.spec.containers[0].securityContext.runAsNonRoot}' 2>/dev/null)
USERID=$(kubectl get pod jewel-pod -n jewel -o jsonpath='{.spec.containers[0].securityContext.runAsUser}' 2>/dev/null)
if [ "$NONROOT" = "true" ] && [ "$USERID" = "1000" ]; then
    echo "Success: runAsNonRoot=true and runAsUser=1000"
    exit 0
else
    echo "Error: non-root settings incorrect (got $NONROOT / $USERID)"
    exit 1
fi
