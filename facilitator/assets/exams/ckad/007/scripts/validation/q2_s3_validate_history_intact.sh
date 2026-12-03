#!/bin/bash

# Validate the seeded revisions 1..4 are still in the history (the release was
# not reinstalled) AND a NEW revision was appended by the repair. The seeded
# history 1..4 alone is the setup state, so the newest revision must be 5 or
# higher - a rollback or corrective upgrade appends one, a reinstall would not.

HIST=$(helm history shop -n q02 2>/dev/null)
if [ -z "$HIST" ]; then
    echo "Error: no history found for release shop in namespace q02"
    exit 1
fi

for r in 1 2 3 4; do
    if ! printf '%s\n' "$HIST" | grep -Eq "^[[:space:]]*${r}[[:space:]]"; then
        echo "Error: revision $r is missing from the history of shop - the original release must not be reinstalled"
        exit 1
    fi
done

MAX=$(printf '%s\n' "$HIST" | awk '$1 ~ /^[0-9]+$/ { if ($1 + 0 > max) max = $1 + 0 } END { print max + 0 }')
if [ "$MAX" -le 4 ]; then
    echo "Error: the history of shop ends at revision $MAX - no new revision was appended (helm rollback shop 2 -n q02 must create one)"
    exit 1
fi

echo "Success: history still contains revisions 1 through 4 and a new revision $MAX was appended"
exit 0
