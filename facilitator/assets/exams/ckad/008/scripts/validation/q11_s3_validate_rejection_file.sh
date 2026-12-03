#!/bin/bash

# Validate the captured quota rejection message.

F="/opt/course/11/out/rejected.txt"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

if ! grep -qi "exceeded quota" "$F"; then
    echo "Error: $F does not contain the quota rejection (expected 'exceeded quota' from creating the oversized pod)"
    exit 1
fi

echo "Success: $F contains the quota rejection message"
exit 0
