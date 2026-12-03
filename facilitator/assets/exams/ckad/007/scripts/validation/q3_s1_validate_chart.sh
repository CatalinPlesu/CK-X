#!/bin/bash

# Validate release api was upgraded: chart webchart-0.2.0 at revision 2, status deployed

LIST=$(helm list -n q03 2>/dev/null)
if ! printf '%s\n' "$LIST" | grep -qE '^[[:space:]]*api[[:space:]]'; then
    echo "Error: release api not found in namespace q03"
    exit 1
fi

if ! printf '%s\n' "$LIST" | awk '$1=="api"' | grep -q 'webchart-0.2.0'; then
    echo "Error: release api is not running chart webchart-0.2.0 (was the upgrade to --version 0.2.0 done?)"
    exit 1
fi

REVISION=$(printf '%s\n' "$LIST" | awk '$1=="api"{print $3}')
if [ "$REVISION" != "2" ]; then
    echo "Error: release api is at revision $REVISION, expected 2 (exactly one upgrade on top of the install)"
    exit 1
fi

if ! helm status api -n q03 2>/dev/null | grep -E '^STATUS:[[:space:]]*deployed' > /dev/null; then
    echo "Error: release api is not in status deployed"
    exit 1
fi

echo "Success: release api is deployed at revision 2 from chart webchart-0.2.0"
exit 0
