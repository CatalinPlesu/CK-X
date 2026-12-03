#!/bin/bash

# Validate Cert site: spec.hosts == {example.org, www.example.org} (as a
# SET, order-independent) and spec.days == 90
HOSTS_RAW=$(kubectl get cert site -n q11 -o jsonpath='{.spec.hosts[*]}' 2>/dev/null)
DAYS=$(kubectl get cert site -n q11 -o jsonpath='{.spec.days}' 2>/dev/null)

if [ -z "$HOSTS_RAW" ]; then
    echo "Error: Cert 'site' does not exist in 'q11' (or has no spec.hosts)"
    exit 1
fi

ACTUAL=$(printf '%s\n' $HOSTS_RAW | sort | tr '\n' ' ' | sed 's/[[:space:]]*$//')
EXPECTED="example.org www.example.org"

if [ "$ACTUAL" = "$EXPECTED" ] && [ "$DAYS" = "90" ]; then
    echo "Success: Cert site has hosts example.org,www.example.org and days 90"
    exit 0
else
    echo "Error: Cert site wrong - hosts '$HOSTS_RAW' (want example.org + www.example.org in any order), days '$DAYS' (want 90)"
    exit 1
fi
