#!/bin/bash

# Validate the revision history
REVISIONS=$(helm history bounty-app -n bounty -o json 2>/dev/null | grep -o '"revision"' | wc -l)
if [ "$REVISIONS" -ge 3 ] 2>/dev/null; then
    echo "Success: release has $REVISIONS revisions"
    exit 0
else
    echo "Error: release has only $REVISIONS revision(s); rollback history incomplete"
    exit 1
fi
