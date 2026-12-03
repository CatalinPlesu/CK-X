#!/bin/bash

# Validate the CRD enables the status subresource
# (jsonpath prints '{}' when present, empty string when absent)
CRD=widgets.q09.exam.example.com
if ! kubectl get crd "$CRD" &> /dev/null; then
    echo "Error: CRD 'widgets.q09.exam.example.com' is not applied (not found)"
    exit 1
fi

SUB=$(kubectl get crd "$CRD" -o jsonpath='{.spec.versions[0].subresources.status}' 2>/dev/null)

if [ -n "$SUB" ]; then
    echo "Success: status subresource is enabled on v1 ($SUB)"
    exit 0
else
    echo "Error: status subresource is NOT enabled - spec.versions[0].subresources.status missing"
    exit 1
fi
