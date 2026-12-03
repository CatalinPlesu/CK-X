#!/bin/bash

# Validate the serviceaccount exists and is used

if ! kubectl get serviceaccount billet-sa -n billet &> /dev/null; then
    echo "Error: ServiceAccount billet-sa does not exist in namespace billet"
    exit 1
fi

SA=$(kubectl get pod billet-pod -n billet -o jsonpath='{.spec.serviceAccountName}' 2>/dev/null)

if [ "$SA" = "billet-sa" ]; then
    echo "Success: pod runs as ServiceAccount billet-sa"
    exit 0
else
    echo "Error: pod serviceAccountName is '$SA' (expected billet-sa)"
    exit 1
fi
