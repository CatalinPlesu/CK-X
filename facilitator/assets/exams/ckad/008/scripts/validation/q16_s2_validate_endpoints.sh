#!/bin/bash

# Validate web-svc has exactly 2 endpoints.

sleep 10

CNT=$(kubectl get endpoints web-svc -n q16 -o jsonpath='{.subsets[0].addresses[*].ip}' 2> /dev/null | wc -w)
if [ "${CNT}" -ne 2 ]; then
    echo "Error: web-svc has $CNT endpoint address(es), expected 2"
    exit 1
fi

echo "Success: web-svc has 2 endpoints"
exit 0
