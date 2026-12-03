#!/bin/bash

# Validate the update strategy
STRATEGY=$(kubectl get deployment prosperity-app -n prosperity -o jsonpath='{.spec.strategy.type}' 2>/dev/null)
SURGE=$(kubectl get deployment prosperity-app -n prosperity -o jsonpath='{.spec.strategy.rollingUpdate.maxSurge}' 2>/dev/null)
UNAVAILABLE=$(kubectl get deployment prosperity-app -n prosperity -o jsonpath='{.spec.strategy.rollingUpdate.maxUnavailable}' 2>/dev/null)
if [ "$STRATEGY" = "RollingUpdate" ] && [ "$SURGE" = "1" ] && [ "$UNAVAILABLE" = "0" ]; then
    echo "Success: RollingUpdate with maxSurge=1 maxUnavailable=0"
    exit 0
else
    echo "Error: strategy incorrect (got $STRATEGY / $SURGE / $UNAVAILABLE)"
    exit 1
fi
