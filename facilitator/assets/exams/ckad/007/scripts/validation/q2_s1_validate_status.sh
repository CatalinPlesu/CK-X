#!/bin/bash

# Validate release shop is deployed and the history has grown past the seeded 4 revisions

if ! helm list -n q02 2>/dev/null | grep -qE '^[[:space:]]*shop[[:space:]]'; then
    echo "Error: release shop not found in namespace q02"
    exit 1
fi

REVISION=$(helm list -n q02 2>/dev/null | awk '$1=="shop"{print $3}')
case "$REVISION" in
    ''|*[!0-9]*) echo "Error: could not read the revision of release shop"; exit 1 ;;
esac

if [ "$REVISION" -lt 5 ] 2>/dev/null; then
    echo "Error: release shop is at revision $REVISION, expected 5 or later (setup left 4 revisions; the rescue rollback appends one)"
    exit 1
fi

if ! helm status shop -n q02 2>/dev/null | grep -E '^STATUS:[[:space:]]*deployed' > /dev/null; then
    echo "Error: release shop is not in status deployed"
    exit 1
fi

echo "Success: release shop is deployed at revision $REVISION"
exit 0
