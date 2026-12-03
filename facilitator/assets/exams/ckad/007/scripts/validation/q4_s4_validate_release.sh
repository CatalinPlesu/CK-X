#!/bin/bash

# Validate release notes is deployed from chart notes-0.3.0 with user value greeting howdy

LIST=$(helm list -n q04 2>/dev/null)
if ! printf '%s\n' "$LIST" | grep -qE '^[[:space:]]*notes[[:space:]]'; then
    echo "Error: release notes not found in namespace q04 (install the packaged archive with --set greeting=howdy)"
    exit 1
fi

if ! printf '%s\n' "$LIST" | awk '$1=="notes"' | grep -q 'notes-0.3.0'; then
    echo "Error: release notes is not running chart notes-0.3.0"
    exit 1
fi

if ! helm status notes -n q04 2>/dev/null | grep -E '^STATUS:[[:space:]]*deployed' > /dev/null; then
    echo "Error: release notes is not in status deployed"
    exit 1
fi

if ! helm get values notes -n q04 2>/dev/null | grep -Eq '^[[:space:]]*greeting:[[:space:]]*\"?howdy\"?[[:space:]]*$'; then
    echo "Error: the release values do not show greeting howdy (install with --set greeting=howdy)"
    exit 1
fi

echo "Success: release notes is deployed from chart notes-0.3.0 with greeting howdy"
exit 0
