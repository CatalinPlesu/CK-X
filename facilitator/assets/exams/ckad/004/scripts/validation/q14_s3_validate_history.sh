#!/bin/bash

# Validate the upgrade and the rollback both happened through helm

REVISIONS=$(helm history forge-web -n wrought -o json 2>/dev/null | grep -o '"revision"' | wc -l)

if [ "$REVISIONS" -ge 4 ] 2>/dev/null; then
    echo "Success: release has $REVISIONS revisions"
    exit 0
else
    echo "Error: release has only $REVISIONS revision(s); the upgrade/rollback never went through helm"
    exit 1
fi
