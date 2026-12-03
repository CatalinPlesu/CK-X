#!/bin/bash

# Validate the original overrides survived the upgrade: replicaCount 2, image.tag 1.25, env FEATURE_X on.
# The kept values alone are the SEEDED state, so the upgrade itself must also
# have happened: release api deployed from chart webchart-0.2.0 at revision 2+.

LIST=$(helm list -n q03 2>/dev/null)
if ! printf '%s\n' "$LIST" | grep -qE '^[[:space:]]*api[[:space:]]'; then
    echo "Error: release api not found in namespace q03"
    exit 1
fi

if ! printf '%s\n' "$LIST" | awk '$1=="api"' | grep -q 'webchart-0.2.0'; then
    echo "Error: release api is not running chart webchart-0.2.0 - the upgrade to 0.2.0 has not been done"
    exit 1
fi

REVISION=$(printf '%s\n' "$LIST" | awk '$1=="api"{print $3}')
case "$REVISION" in
    ''|*[!0-9]*) echo "Error: could not read the revision of release api"; exit 1 ;;
esac
if [ "$REVISION" -lt 2 ] 2>/dev/null; then
    echo "Error: release api is at revision $REVISION, expected 2 or later (the upgrade must have run)"
    exit 1
fi

VALUES=$(helm get values api -n q03 2>/dev/null)
if [ -z "$VALUES" ]; then
    echo "Error: could not read user-supplied values of release api"
    exit 1
fi

FAIL=0
printf '%s\n' "$VALUES" | grep -Eq '^replicaCount:[[:space:]]*2[[:space:]]*$' \
    || { echo "Error: the values no longer show replicaCount 2"; FAIL=1; }
printf '%s\n' "$VALUES" | grep -Eq '^[[:space:]]*tag:[[:space:]]*"?1\.25"?[[:space:]]*$' \
    || { echo "Error: the values no longer show image.tag 1.25 (did the 0.2.0 default 1.26 slip in? use --reuse-values)"; FAIL=1; }
printf '%s\n' "$VALUES" | grep -Eq '^[[:space:]]*FEATURE_X:[[:space:]]*"?on"?[[:space:]]*$' \
    || { echo "Error: the values no longer show env FEATURE_X on"; FAIL=1; }

if [ "$FAIL" -eq 0 ]; then
    echo "Success: upgrade to webchart 0.2.0 done and kept overrides survive (replicaCount 2, image.tag 1.25, env FEATURE_X on)"
    exit 0
fi
exit 1
