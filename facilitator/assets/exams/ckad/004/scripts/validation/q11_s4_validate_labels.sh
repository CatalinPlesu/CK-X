#!/bin/bash

# Validate commonLabels stamped the pod template

TPL_LABEL=$(kubectl get deployment crucible-app -n crucible -o jsonpath='{.spec.template.metadata.labels.app}' 2>/dev/null)

if [ "$TPL_LABEL" = "crucible-app" ]; then
    echo "Success: pod template has app=crucible-app"
    exit 0
else
    echo "Error: pod template app label is '$TPL_LABEL' (expected crucible-app)"
    exit 1
fi
