#!/bin/bash

# Validate commonLabels reached the deployment and its pod template

DEP_LABEL=$(kubectl get deployment ember-app -n ember -o jsonpath='{.metadata.labels.tier}' 2>/dev/null)
TPL_LABEL=$(kubectl get deployment ember-app -n ember -o jsonpath='{.spec.template.metadata.labels.tier}' 2>/dev/null)

if [ "$DEP_LABEL" = "web" ] && [ "$TPL_LABEL" = "web" ]; then
    echo "Success: tier=web label on object and pod template"
    exit 0
else
    echo "Error: labels are deployment='$DEP_LABEL' template='$TPL_LABEL' (expected web/web)"
    exit 1
fi
