#!/bin/bash

# Validate init-wait's command is a DNS wait loop for db-service
# (grep command + args for nslookup AND db-service)

CMD=$(kubectl get job data-processor -n initjob -o jsonpath='{.spec.template.spec.initContainers[?(@.name=="init-wait")].command[*]}' 2>/dev/null)
ARGS=$(kubectl get job data-processor -n initjob -o jsonpath='{.spec.template.spec.initContainers[?(@.name=="init-wait")].args[*]}' 2>/dev/null)
FULL_CMD="$CMD $ARGS"

if echo "$FULL_CMD" | grep -q 'nslookup' && echo "$FULL_CMD" | grep -q 'db-service'; then
    echo "Success: init-wait loops until db-service resolves (nslookup wait loop)"
    exit 0
else
    echo "Error: init-wait command is not a DNS wait loop (got command: $FULL_CMD)"
    exit 1
fi
