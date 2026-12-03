#!/bin/bash

# Validate `kubectl get wd -n q09` works through the shortName and shows
# BOTH Widgets under the custom printer columns SIZE and COLOR
OUT=$(kubectl get wd -n q09 2>&1)
RC=$?

if [ "$RC" -ne 0 ]; then
    echo "Error: 'kubectl get wd -n q09' failed (rc=$RC): $OUT"
    exit 1
fi

HEADER=$(echo "$OUT" | head -n 1)

if ! echo "$HEADER" | grep -qw SIZE || ! echo "$HEADER" | grep -qw COLOR; then
    echo "Error: printer columns missing - header is '$HEADER' (want NAME ... SIZE ... COLOR)"
    exit 1
fi

if ! echo "$OUT" | grep -qw w1 || ! echo "$OUT" | grep -qw w2; then
    echo "Error: Widgets w1 and/or w2 missing from 'kubectl get wd' output:"
    echo "$OUT"
    exit 1
fi

echo "Success: kubectl get wd -n q09 lists w1 and w2 with SIZE and COLOR columns (header: $HEADER)"
exit 0
