#!/bin/bash

# Validate release blog is deployed at revision 1 from chart webchart-0.1.0

LIST=$(helm list -n q01 2>/dev/null)
if ! printf '%s\n' "$LIST" | grep -qE '^[[:space:]]*blog[[:space:]]'; then
    echo "Error: release blog not found in namespace q01 (was the chart installed from the exam repo?)"
    exit 1
fi

if ! printf '%s\n' "$LIST" | awk '$1=="blog"' | grep -q 'webchart-0.1.0'; then
    echo "Error: release blog is not running chart webchart-0.1.0 (install with --version 0.1.0)"
    exit 1
fi

REVISION=$(printf '%s\n' "$LIST" | awk '$1=="blog"{print $3}')
if [ "$REVISION" != "1" ]; then
    echo "Error: release blog is at revision $REVISION, expected revision 1 (a fresh install, no extra upgrades)"
    exit 1
fi

if ! helm status blog -n q01 2>/dev/null | grep -E '^STATUS:[[:space:]]*deployed' > /dev/null; then
    echo "Error: release blog is not in status deployed"
    exit 1
fi

echo "Success: release blog is deployed at revision 1 from chart webchart-0.1.0"
exit 0
