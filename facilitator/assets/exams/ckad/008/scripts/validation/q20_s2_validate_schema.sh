#!/bin/bash

# Validate the schema: required name, size default 3, color enum.

REQUIRED=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.required[*]}' 2> /dev/null)
if ! printf '%s' "$REQUIRED" | grep -qw "name"; then
    echo "Error: schema does not require 'name' (required: $REQUIRED)"
    exit 1
fi

DEFSIZE=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.size.default}' 2> /dev/null)
if [ "$DEFSIZE" != "3" ]; then
    echo "Error: size default is '$DEFSIZE', expected 3"
    exit 1
fi

SIZETYPE=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.size.type}' 2> /dev/null)
if [ "$SIZETYPE" != "integer" ]; then
    echo "Error: size type is '$SIZETYPE', expected integer"
    exit 1
fi

COLORS=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.color.enum[*]}' 2> /dev/null)
for c in red green blue; do
    if ! printf '%s' "$COLORS" | grep -qw "$c"; then
        echo "Error: color enum does not include $c (enum: $COLORS)"
        exit 1
    fi
done

echo "Success: schema enforces required name, integer size default 3 and the color enum"
exit 0
