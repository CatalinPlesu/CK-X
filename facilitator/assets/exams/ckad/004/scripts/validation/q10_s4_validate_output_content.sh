#!/bin/bash

# Validate the lookup names the service

OUT="/opt/course/10/srv.txt"
if [ -f "$OUT" ] && grep -q 'ledger-headless' "$OUT"; then
    echo "Success: output references ledger-headless"
    exit 0
else
    echo "Error: output does not reference ledger-headless"
    exit 1
fi
