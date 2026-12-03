#!/bin/bash

# Validate the helm show values capture.

F="/opt/course/18/out/values.txt"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

if ! grep -q "replicaCount" "$F"; then
    echo "Error: $F does not look like bitnami/nginx values (no replicaCount key) - use helm show values bitnami/nginx"
    exit 1
fi

echo "Success: $F contains the bitnami/nginx default values"
exit 0
