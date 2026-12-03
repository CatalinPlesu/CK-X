#!/bin/bash

# Validate the status subresource and the SIZE printer column.

SUB=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.versions[0].subresources.status.enabled}' 2> /dev/null)
if [ "$SUB" != "true" ]; then
    echo "Error: the status subresource is not enabled"
    exit 1
fi

COLNAME=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.versions[0].additionalPrinterColumns[0].name}' 2> /dev/null)
COLPATH=$(kubectl get crd widgets.example.com -o jsonpath='{.spec.versions[0].additionalPrinterColumns[0].jsonPath}' 2> /dev/null)
if [ "$COLNAME" != "SIZE" ]; then
    echo "Error: printer column name is '$COLNAME', expected SIZE"
    exit 1
fi
if ! printf '%s' "$COLPATH" | grep -q ".spec.size"; then
    echo "Error: printer column jsonPath is '$COLPATH', expected .spec.size"
    exit 1
fi

echo "Success: status subresource enabled and SIZE printer column on .spec.size"
exit 0
