#!/bin/bash

# Validate the color enum allows only red, blue, green
ENUM=$(kubectl get crd widgets.q16.example.com -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.color.enum[*]}' 2>/dev/null)

if [[ " $ENUM " == *" red "* && " $ENUM " == *" blue "* && " $ENUM " == *" green "* ]]; then
    echo "Success: color enum contains red, blue, green (got: $ENUM)"
    exit 0
else
    echo "Error: color enum must contain red, blue and green (got: '$ENUM')"
    exit 1
fi
