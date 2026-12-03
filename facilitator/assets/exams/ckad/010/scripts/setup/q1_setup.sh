#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 1: labelled ConfigMaps in pine-project1 and pine-project2

# This script owns both namespaces, so recreate them to guarantee a clean,
# deterministic state. Leftover deletions or added labels from a previous
# exam run must not survive into this one.
for NS in pine-project1 pine-project2; do
    if kubectl get namespace $NS &> /dev/null; then
        kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
        for i in $(seq 1 30); do
            kubectl get namespace $NS &> /dev/null || break
            sleep 2
        done
    fi
    for i in $(seq 1 10); do
    kubectl create namespace $NS 2> /dev/null && break
    echo "Retrying namespace creation..."
    sleep 3
done
kubectl get namespace $NS &> /dev/null || echo "ERROR: namespace $NS could not be created"
done

# pine-project1: 24 ConfigMaps across several purposes, exactly 14 of them
# purpose=cache, plus a few with no purpose label at all
for pair in \
    "cf-0d1e2f cache" "cf-12abcd cache" "cf-1a3b5d cache" "cf-2d3e4f cache" \
    "cf-3a4b5c cache" "cf-5a6b7c cache" "cf-6d7e8f cache" "cf-7a8b9c cache" \
    "cf-7d9e1b cache" "cf-8d9e0f cache" "cf-9a0b1c cache" "cf-a1b2c3 cache" \
    "cf-bcdef0 cache" "cf-d4e5f6 cache" \
    "cf-0a1b2e app-config" "cf-3c4d5b app-config" "cf-6f7a8b app-config" \
    "cf-1f2e3d feature-flags" "cf-4f5e6d feature-flags" "cf-7f8e9d feature-flags" \
    "cf-2f3a4b archive" "cf-9c0d1e archive" \
    "cf-5d6e7c none" "cf-8a9b0c none"; do
    NAME=$(echo $pair | awk '{print $1}')
    LABEL=$(echo $pair | awk '{print $2}')
    kubectl -n pine-project1 create configmap $NAME --from-literal=key=value > /dev/null
    if [ "$LABEL" != "none" ]; then
        kubectl -n pine-project1 label configmap $NAME purpose=$LABEL > /dev/null
    fi
done

# pine-project2: 4 expired ConfigMaps the candidate has to delete, the rest
# must survive
for pair in \
    "cf-e0e167 expired" "cf-eaeb01 expired" "cf-eced23 expired" "cf-eeef45 expired" \
    "cf-001122 app-config" "cf-aabb01 cache" \
    "cf-ccdd23 feature-flags" "cf-eeff45 feature-flags" \
    "cf-334455 none"; do
    NAME=$(echo $pair | awk '{print $1}')
    LABEL=$(echo $pair | awk '{print $2}')
    kubectl -n pine-project2 create configmap $NAME --from-literal=key=value > /dev/null
    if [ "$LABEL" != "none" ]; then
        kubectl -n pine-project2 label configmap $NAME purpose=$LABEL > /dev/null
    fi
done

mkdir -p /course/1
# remove stale output from a previous run
rm -f /course/1/cf-count

echo "Setup complete for Question 1: ConfigMaps ready in 'pine-project1' and 'pine-project2'"
exit 0
