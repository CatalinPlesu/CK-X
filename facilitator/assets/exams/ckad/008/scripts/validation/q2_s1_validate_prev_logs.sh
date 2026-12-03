#!/bin/bash

# Validate the --previous logs capture contains the deterministic marker.

F="/opt/course/2/out/prev-logs.txt"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

if ! grep -q "boom-permission-denied" "$F"; then
    echo "Error: $F does not contain the error from the failed attempt (boom-permission-denied)"
    exit 1
fi

echo "Success: $F contains the previous container's error output"
exit 0
