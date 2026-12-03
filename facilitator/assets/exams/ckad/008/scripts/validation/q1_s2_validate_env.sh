#!/bin/bash

# Validate the live pod carries APP_ENV=prod.

VAL=$(kubectl get pod core -n q01 -o jsonpath='{.spec.containers[0].env[?(@.name=="APP_ENV")].value}' 2> /dev/null)
if [ "$VAL" != "prod" ]; then
    echo "Error: pod core does not set env APP_ENV=prod (found: '$VAL')"
    exit 1
fi

echo "Success: pod core sets APP_ENV=prod"
exit 0
