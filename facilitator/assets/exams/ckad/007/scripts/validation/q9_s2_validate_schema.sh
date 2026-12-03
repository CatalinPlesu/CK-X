#!/bin/bash

# Validate the schema: size (integer, minimum 1, maximum 10, required) and
# color (string, enum EXACTLY red/green/blue, default green, required)
CRD=widgets.q09.exam.example.com
if ! kubectl get crd "$CRD" &> /dev/null; then
    echo "Error: CRD 'widgets.q09.exam.example.com' is not applied (not found)"
    exit 1
fi

P='properties.spec'
SIZE_TYPE=$(kubectl get crd "$CRD" -o jsonpath="{.spec.versions[0].schema.openAPIV3Schema.$P.properties.size.type}" 2>/dev/null)
SIZE_MIN=$(kubectl get crd "$CRD" -o jsonpath="{.spec.versions[0].schema.openAPIV3Schema.$P.properties.size.minimum}" 2>/dev/null)
SIZE_MAX=$(kubectl get crd "$CRD" -o jsonpath="{.spec.versions[0].schema.openAPIV3Schema.$P.properties.size.maximum}" 2>/dev/null)
REQUIRED=$(kubectl get crd "$CRD" -o jsonpath="{.spec.versions[0].schema.openAPIV3Schema.$P.required[*]}" 2>/dev/null)
COLOR_TYPE=$(kubectl get crd "$CRD" -o jsonpath="{.spec.versions[0].schema.openAPIV3Schema.$P.properties.color.type}" 2>/dev/null)
ENUM=$(kubectl get crd "$CRD" -o jsonpath="{.spec.versions[0].schema.openAPIV3Schema.$P.properties.color.enum[*]}" 2>/dev/null)
DEFAULT=$(kubectl get crd "$CRD" -o jsonpath="{.spec.versions[0].schema.openAPIV3Schema.$P.properties.color.default}" 2>/dev/null)
ENUM_COUNT=$(echo $ENUM | wc -w)

if [ "$SIZE_TYPE" = "integer" ] && [ "$SIZE_MIN" = "1" ] && [ "$SIZE_MAX" = "10" ] \
   && [[ " $REQUIRED " == *" size "* ]] && [[ " $REQUIRED " == *" color "* ]] \
   && [ "$COLOR_TYPE" = "string" ] && [ "$ENUM_COUNT" = "3" ] \
   && [[ " $ENUM " == *" red "* ]] && [[ " $ENUM " == *" green "* ]] && [[ " $ENUM " == *" blue "* ]] \
   && [ "$DEFAULT" = "green" ]; then
    echo "Success: schema correct - size integer min=1 max=10 required, color string enum {red,green,blue} default green"
    exit 0
else
    echo "Error: schema wrong - size type '$SIZE_TYPE' (want integer), min '$SIZE_MIN' (want 1), max '$SIZE_MAX' (want 10), required '$REQUIRED' (want size+color), color type '$COLOR_TYPE' (want string), enum '$ENUM' (count $ENUM_COUNT, want exactly red green blue), default '$DEFAULT' (want green)"
    exit 1
fi
