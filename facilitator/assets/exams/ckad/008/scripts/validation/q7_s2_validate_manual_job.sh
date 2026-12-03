#!/bin/bash

# Validate the manual job was created from the cronjob.

if ! kubectl get job manual-tick -n q07 > /dev/null 2>&1; then
    echo "Error: Job manual-tick does not exist in namespace q07"
    exit 1
fi

if ! kubectl get job manual-tick -n q07 -o jsonpath='{.metadata.ownerReferences[0].name}' 2> /dev/null | grep -q "ticker"; then
    echo "Error: manual-tick is not owned by the ticker cronjob - create it with --from=cronjob/ticker"
    exit 1
fi

echo "Success: manual-tick exists and is owned by the ticker cronjob"
exit 0
