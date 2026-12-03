#!/bin/bash

# Validate the rollback tool trail

if helm history forge-web -n wrought -o json 2>/dev/null | grep -q 'Rollback to 2'; then
    echo "Success: history shows a rollback to revision 2"
    exit 0
else
    echo "Error: no 'Rollback to 2' entry in the history (was helm rollback used?)"
    exit 1
fi
