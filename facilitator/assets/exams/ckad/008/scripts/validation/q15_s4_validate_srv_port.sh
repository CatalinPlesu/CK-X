#!/bin/bash

# Validate the SRV capture references port 8080.

F="/opt/course/15/out/q15-srv.txt"
if ! grep -q "8080" "$F" 2> /dev/null; then
    echo "Error: $F does not reference port 8080"
    exit 1
fi

echo "Success: SRV output references port 8080"
exit 0
