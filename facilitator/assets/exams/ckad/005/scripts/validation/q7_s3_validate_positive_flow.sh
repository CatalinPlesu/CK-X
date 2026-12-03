#!/bin/bash

# End-to-end positive flow: net-client must reach api-svc
# Retried to give the NetworkPolicy controller time to propagate

for i in 1 2 3; do
    if kubectl exec -n harbor deploy/net-client -- wget -q -O- -T 5 http://api-svc > /dev/null 2>&1; then
        echo "Success: net-client can reach api-svc"
        exit 0
    fi
    sleep 3
done

echo "Error: net-client cannot reach api-svc (allow-api rule wrong, or policies not applied)"
exit 1
