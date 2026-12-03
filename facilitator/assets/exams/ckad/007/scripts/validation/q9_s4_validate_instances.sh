#!/bin/bash

# Validate both Widget instances: w1 (size 3, color DEFAULTED to green) and
# w2 (size 5, color blue) - spec fields only, never .status
W1_SIZE=$(kubectl get widget w1 -n q09 -o jsonpath='{.spec.size}' 2>/dev/null)
W1_COLOR=$(kubectl get widget w1 -n q09 -o jsonpath='{.spec.color}' 2>/dev/null)
W2_SIZE=$(kubectl get widget w2 -n q09 -o jsonpath='{.spec.size}' 2>/dev/null)
W2_COLOR=$(kubectl get widget w2 -n q09 -o jsonpath='{.spec.color}' 2>/dev/null)

if [ "$W1_SIZE" = "3" ] && [ "$W1_COLOR" = "green" ] && [ "$W2_SIZE" = "5" ] && [ "$W2_COLOR" = "blue" ]; then
    echo "Success: Widget w1 has size=3 color=green (defaulted), Widget w2 has size=5 color=blue"
    exit 0
else
    echo "Error: Widget instances wrong - w1 size '$W1_SIZE' (want 3) color '$W1_COLOR' (want green defaulted), w2 size '$W2_SIZE' (want 5) color '$W2_COLOR' (want blue)"
    exit 1
fi
