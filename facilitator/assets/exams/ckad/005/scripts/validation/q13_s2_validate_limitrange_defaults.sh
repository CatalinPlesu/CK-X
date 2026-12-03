#!/bin/bash

# Validate the injected defaults (spec-only, no pods required)
DEF_CPU=$(kubectl get limitrange dockyard-limits -n dockyard -o jsonpath='{.spec.limits[0].default.cpu}' 2>/dev/null)
DEF_MEM=$(kubectl get limitrange dockyard-limits -n dockyard -o jsonpath='{.spec.limits[0].default.memory}' 2>/dev/null)
REQ_CPU=$(kubectl get limitrange dockyard-limits -n dockyard -o jsonpath='{.spec.limits[0].defaultRequest.cpu}' 2>/dev/null)
REQ_MEM=$(kubectl get limitrange dockyard-limits -n dockyard -o jsonpath='{.spec.limits[0].defaultRequest.memory}' 2>/dev/null)

if [ "$DEF_CPU" = "500m" ] && [ "$DEF_MEM" = "512Mi" ] && [ "$REQ_CPU" = "200m" ] && [ "$REQ_MEM" = "256Mi" ]; then
    echo "Success: defaults are request cpu 200m / memory 256Mi, limit cpu 500m / memory 512Mi"
    exit 0
else
    echo "Error: defaults wrong - request cpu '$REQ_CPU' (want 200m), limit cpu '$DEF_CPU' (want 500m), request memory '$REQ_MEM' (want 256Mi), limit memory '$DEF_MEM' (want 512Mi)"
    exit 1
fi
