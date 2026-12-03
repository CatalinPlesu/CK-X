#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 6: clean state for Pod pod6 in default

# default is shared between questions and not owned by this script, only
# make sure it exists
if ! kubectl get namespace default &> /dev/null; then
    for i in $(seq 1 10); do
        kubectl create namespace default 2> /dev/null && break
        echo "Retrying namespace creation..."
        sleep 3
    done
fi

# remove a pod6 a previous exam run may have left behind, otherwise the pod
# checks would pass without the candidate doing anything
kubectl -n default delete pod pod6 --ignore-not-found=true --force --grace-period=0 2> /dev/null

echo "Setup complete for Question 6: clean state for Pod 'pod6' in namespace 'default'"
exit 0
