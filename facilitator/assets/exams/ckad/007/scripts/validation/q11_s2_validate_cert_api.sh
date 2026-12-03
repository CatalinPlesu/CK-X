#!/bin/bash

# Validate Cert api: host api.example.org and days 30 (the schema DEFAULT
# - omitted in the manifest, so it must read 30 from the live object)
HOSTS_RAW=$(kubectl get cert api -n q11 -o jsonpath='{.spec.hosts[*]}' 2>/dev/null)
DAYS=$(kubectl get cert api -n q11 -o jsonpath='{.spec.days}' 2>/dev/null)

if [ "$HOSTS_RAW" = "api.example.org" ] && [ "$DAYS" = "30" ]; then
    echo "Success: Cert api has host api.example.org and days 30 (defaulted)"
    exit 0
else
    echo "Error: Cert api wrong - hosts '$HOSTS_RAW' (want api.example.org), days '$DAYS' (want 30 via schema default)"
    exit 1
fi
