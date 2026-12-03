#!/bin/bash

# Validate the probe path is untouched

PATH_V=$(kubectl get deployment tuyere-web -n tuyere -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.path}' 2>/dev/null)

if [ "$PATH_V" = "/" ]; then
    echo "Success: probe path is /"
    exit 0
else
    echo "Error: probe path is '$PATH_V' (expected /)"
    exit 1
fi
