#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 3: ensure namespace neptune exists (job is created by the candidate)

NS=neptune

# neptune is owned by the Question 2 setup, only make sure it exists
if ! kubectl get namespace $NS &> /dev/null; then
    kubectl create namespace $NS
fi

# Workspace for the Job template the candidate saves and edits
mkdir -p /course/3
# remove stale output from a previous run
rm -f /course/3/job.yaml

echo "Setup complete for Question 3: namespace 'neptune' and /course/3 ready"
exit 0
