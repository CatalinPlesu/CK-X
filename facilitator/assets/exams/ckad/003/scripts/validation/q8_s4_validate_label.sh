#!/bin/bash

# Validate the common label
LABEL=$(kubectl get deployment my-app -n grain -o jsonpath='{.spec.template.metadata.labels.env}' 2>/dev/null)
if [ "$LABEL" = "prod" ]; then
    echo "Success: label env=prod applied"
    exit 0
else
    echo "Error: label env=prod missing (got '$LABEL')"
    exit 1
fi
