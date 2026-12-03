#!/bin/bash

# Validate the init container name
INIT=$(kubectl get job gold-miner -n gold -o jsonpath='{.spec.template.spec.initContainers[0].name}' 2>/dev/null)
if [ "$INIT" = "setup" ]; then
    echo "Success: Init container 'setup' is present"
    exit 0
else
    echo "Error: Init container 'setup' missing (got '$INIT')"
    exit 1
fi
