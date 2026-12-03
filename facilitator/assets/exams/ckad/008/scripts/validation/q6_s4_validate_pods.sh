#!/bin/bash

# Validate five job pods finished successfully.

OK=$(kubectl get pods -n q06 -l job-name=batcher --no-headers 2> /dev/null | grep -c "Completed")
if [ "${OK:-0}" -lt 5 ] 2> /dev/null; then
    echo "Error: only $OK pods with job-name=batcher completed successfully"
    exit 1
fi

echo "Success: five batcher pods completed"
exit 0
