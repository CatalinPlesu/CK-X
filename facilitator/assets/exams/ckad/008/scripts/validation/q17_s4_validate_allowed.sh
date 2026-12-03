#!/bin/bash

# Validate LIVE: allowed-client can reach the api service.

sleep 10

BODY=$(kubectl exec allowed-client -n q17 -- wget -q -T 5 -O- http://api 2> /dev/null)
if [ -z "$BODY" ]; then
    echo "Error: allowed-client (access=granted) cannot reach http://api - check the allow policy"
    exit 1
fi

echo "Success: allowed-client reaches the api service"
exit 0
