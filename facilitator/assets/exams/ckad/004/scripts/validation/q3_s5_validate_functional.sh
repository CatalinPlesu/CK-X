#!/bin/bash

# Functional check: the image runs, prints its banner, and is not root

IMG="localhost:5000/forge-cli:v1"

OUT=$(timeout 20 docker run --rm "$IMG" 2>&1)
CODE=$?
if [ $CODE -ne 0 ]; then
    echo "Error: docker run exited with $CODE: $OUT"
    exit 1
fi
if ! echo "$OUT" | grep -qi 'forge-cli'; then
    echo "Error: image output did not contain the forge-cli banner (got: $OUT)"
    exit 1
fi

ID_OUT=$(timeout 20 docker run --rm --entrypoint id "$IMG" 2>&1)
if ! echo "$ID_OUT" | grep -q 'uid='; then
    echo "Error: could not check the runtime user: $ID_OUT"
    exit 1
fi
if echo "$ID_OUT" | grep -q 'uid=0'; then
    echo "Error: image runs as root ($ID_OUT)"
    exit 1
fi

echo "Success: image runs as non-root and prints its banner"
exit 0
