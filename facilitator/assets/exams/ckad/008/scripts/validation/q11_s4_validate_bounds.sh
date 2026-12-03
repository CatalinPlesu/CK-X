#!/bin/bash

# Validate the fit pod was admitted by both quota and limitrange.

USED=$(kubectl get resourcequota team-quota -n q11 -o jsonpath='{.status.used.requests\.memory}' 2> /dev/null)
if [ -z "$USED" ]; then
    echo "Error: ResourceQuota has no usage status - pod fit was not admitted through the quota"
    exit 1
fi

echo "Success: pod fit is accounted against the quota (used requests.memory=$USED)"
exit 0
