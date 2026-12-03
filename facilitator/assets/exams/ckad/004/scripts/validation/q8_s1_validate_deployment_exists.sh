#!/bin/bash

# Validate the overlay was applied into the right namespace

if kubectl get deployment ember-app -n ember &> /dev/null; then
    echo "Success: Deployment ember-app exists in namespace ember"
    exit 0
else
    echo "Error: Deployment ember-app not found in namespace ember"
    exit 1
fi
