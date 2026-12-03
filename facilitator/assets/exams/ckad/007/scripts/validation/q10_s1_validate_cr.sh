#!/bin/bash

# Validate the FIXED Database orders-db exists in q10 with the corrected spec
# (2 pts: all three fields must match)
if ! kubectl get database orders-db -n q10 &> /dev/null; then
    echo "Error: Database 'orders-db' does not exist in 'q10' (apply still failing or wrong name)"
    exit 1
fi

ENGINE=$(kubectl get database orders-db -n q10 -o jsonpath='{.spec.engine}' 2>/dev/null)
STORAGE=$(kubectl get database orders-db -n q10 -o jsonpath='{.spec.storage}' 2>/dev/null)
REPLICAS=$(kubectl get database orders-db -n q10 -o jsonpath='{.spec.replicas}' 2>/dev/null)

if [ "$ENGINE" = "postgres" ] && [ "$STORAGE" = "10Gi" ] && [ "$REPLICAS" = "3" ]; then
    echo "Success: Database orders-db exists in q10 with engine postgres, storage 10Gi, replicas 3"
    exit 0
else
    echo "Error: orders-db spec wrong - engine '$ENGINE' (want postgres), storage '$STORAGE' (want 10Gi), replicas '$REPLICAS' (want 3)"
    exit 1
fi
