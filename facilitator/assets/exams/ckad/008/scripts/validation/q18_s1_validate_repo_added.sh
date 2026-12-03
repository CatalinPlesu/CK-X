#!/bin/bash

# Validate the candidate added the Bitnami repo themselves (candidate helm
# config must register it - setup purges all repos beforehand).

CFG="/home/candidate/.config/helm/repositories.yaml"
if [ ! -f "$CFG" ]; then
    echo "Error: $CFG does not exist - no helm repositories were added"
    exit 1
fi

if ! grep -q "name: bitnami" "$CFG"; then
    echo "Error: repository 'bitnami' is not registered (helm repo add bitnami https://charts.bitnami.com/bitnami)"
    exit 1
fi

if ! grep -A1 "name: bitnami" "$CFG" | grep -q "charts.bitnami.com/bitnami"; then
    echo "Error: the bitnami repository URL is not https://charts.bitnami.com/bitnami"
    exit 1
fi

echo "Success: candidate helm config registers bitnami at the correct URL"
exit 0
