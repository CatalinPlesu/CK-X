#!/bin/bash

# Validate the ConfigMap created from the file with the custom key.

if ! kubectl get configmap appconf -n q09 > /dev/null 2>&1; then
    echo "Error: ConfigMap appconf does not exist in namespace q09"
    exit 1
fi

VAL=$(kubectl get configmap appconf -n q09 -o jsonpath='{.data.settings}' 2> /dev/null)
if [ "$VAL" != "maintenance" ]; then
    echo "Error: ConfigMap appconf key 'settings' is '$VAL', expected 'maintenance' (create with --from-file=settings=...)"
    exit 1
fi

echo "Success: ConfigMap appconf has key settings=maintenance"
exit 0
