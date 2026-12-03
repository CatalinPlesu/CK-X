#!/bin/bash

# Validate Q6 check 2: the base files are untouched (baseline hashes) AND the
# candidate deliverable exists - the overlay kustomization the question asks
# for. An untouched base alone is the seeded state and must not pass.

OVERLAY="/opt/course/6/overlays/prod/kustomization.yaml"
HASHES="/opt/course/6/.baseline-hashes"

if [ ! -s "$OVERLAY" ]; then
    echo "Error: overlay kustomization $OVERLAY is missing or empty - all changes belong in the overlay, not the base"
    exit 1
fi

if [ ! -f "$HASHES" ]; then
    echo "Error: baseline hash file $HASHES is missing - environment problem, rerun the setup"
    exit 1
fi

if sha256sum -c "$HASHES" > /dev/null 2>&1; then
    echo "Success: all base files under /opt/course/6/base are unchanged and the overlay kustomization exists"
    exit 0
fi

MODIFIED=$(sha256sum -c "$HASHES" 2>/dev/null | grep -i FAILED | awk -F': ' '{print $1}' | tr '\n' ' ')
echo "Error: modified base file(s): $MODIFIED- the overlay, not the base, must implement the changes"
exit 1
