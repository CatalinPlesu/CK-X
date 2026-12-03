#!/bin/bash

# Validate the readiness probe points at port 80 path /.

PATH_=$(kubectl get deployment api -n q13 -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.path}' 2> /dev/null)
PORT=$(kubectl get deployment api -n q13 -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.port}' 2> /dev/null)

if [ "$PORT" != "80" ]; then
    echo "Error: readinessProbe port is '$PORT', expected 80 (it was pointing at the wrong 8080)"
    exit 1
fi
if [ "$PATH_" != "/" ]; then
    echo "Error: readinessProbe path is '$PATH_', expected /"
    exit 1
fi

echo "Success: readinessProbe targets GET / on port 80"
exit 0
