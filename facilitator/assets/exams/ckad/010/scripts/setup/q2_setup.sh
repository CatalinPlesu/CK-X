#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 2: clean state for Pod pod1 in default

# default is shared between questions and not owned by this script, only
# make sure it exists
if ! kubectl get namespace default &> /dev/null; then
    for i in $(seq 1 10); do
        kubectl create namespace default 2> /dev/null && break
        echo "Retrying namespace creation..."
        sleep 3
    done
fi

# remove a pod1 a previous exam run may have left behind, otherwise the
# pod check would pass without the candidate doing anything
kubectl -n default delete pod pod1 --ignore-not-found=true --force --grace-period=0 2> /dev/null

mkdir -p /course/2
# remove stale output from a previous run
rm -f /course/2/pod1-status-command.sh

echo "Setup complete for Question 2: clean state for Pod 'pod1' in namespace 'default'"
exit 0
