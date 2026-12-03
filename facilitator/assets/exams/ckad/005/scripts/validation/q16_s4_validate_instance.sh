#!/bin/bash

# Validate the Widget instance was created with the expected spec (never .status - no controller exists)
SIZE=$(kubectl get widget my-widget -n q16 -o jsonpath='{.spec.size}' 2>/dev/null)
COLOR=$(kubectl get widget my-widget -n q16 -o jsonpath='{.spec.color}' 2>/dev/null)

if [ "$SIZE" = "10" ] && [ "$COLOR" = "red" ]; then
    echo "Success: Widget 'my-widget' exists in 'q16' with spec.size=10 and spec.color=red"
    exit 0
else
    echo "Error: Widget 'my-widget' spec wrong - size '$SIZE' (want 10), color '$COLOR' (want red)"
    exit 1
fi
