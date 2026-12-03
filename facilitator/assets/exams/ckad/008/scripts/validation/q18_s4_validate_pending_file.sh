#!/bin/bash

# Validate the stuck-release discovery file.

F="/opt/course/18/out/pending.txt"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

if ! grep -q "stuck-release" "$F"; then
    echo "Error: $F does not mention stuck-release"
    exit 1
fi

if ! grep -qi "pending" "$F"; then
    echo "Error: $F does not contain the release STATUS (pending-install) - use helm list -n q18"
    exit 1
fi

echo "Success: $F reports stuck-release with its pending status"
exit 0
