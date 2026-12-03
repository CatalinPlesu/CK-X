#!/bin/bash

# Validate the secretGenerator block contains the literal DB_PASS=supersecret

KFILE="/opt/course/3/kustomization.yaml"

if [ ! -f "$KFILE" ]; then
    echo "Error: kustomization.yaml not found at $KFILE"
    exit 1
fi

# Extract the secretGenerator block: from its key line up to the next
# top-level key (a line starting with a letter), or end of file
BLOCK=$(sed -n '/^secretGenerator:/,/^[A-Za-z]/p' "$KFILE")

if printf '%s\n' "$BLOCK" | grep -q 'DB_PASS=supersecret'; then
    echo "Success: secretGenerator contains the literal DB_PASS=supersecret"
    exit 0
else
    echo "Error: no DB_PASS=supersecret literal inside the secretGenerator block"
    exit 1
fi
