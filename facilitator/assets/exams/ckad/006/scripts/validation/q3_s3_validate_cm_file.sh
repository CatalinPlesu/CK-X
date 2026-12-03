#!/bin/bash

# Validate the configMapGenerator block references config.properties

KFILE="/opt/course/3/kustomization.yaml"

if [ ! -f "$KFILE" ]; then
    echo "Error: kustomization.yaml not found at $KFILE"
    exit 1
fi

# Extract the configMapGenerator block: from its key line up to the next
# top-level key (a line starting with a letter)
BLOCK=$(sed -n '/^configMapGenerator:/,/^[A-Za-z]/p' "$KFILE")

if printf '%s\n' "$BLOCK" | grep -q 'config.properties'; then
    echo "Success: configMapGenerator references config.properties"
    exit 0
else
    echo "Error: config.properties is not referenced inside the configMapGenerator block"
    exit 1
fi
