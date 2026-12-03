#!/bin/bash

# Validate the schema marks size and color as required
REQUIRED=$(kubectl get crd widgets.q16.example.com -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.required[*]}' 2>/dev/null)

if [[ " $REQUIRED " == *" size "* && " $REQUIRED " == *" color "* ]]; then
    echo "Success: schema spec.required contains size and color (got: $REQUIRED)"
    exit 0
else
    echo "Error: spec.required must contain size and color (got: '$REQUIRED')"
    exit 1
fi
