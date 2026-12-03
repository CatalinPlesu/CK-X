#!/bin/bash

# Validate the revision-2 history capture.

F="/opt/course/4/out/revision2.txt"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

if ! grep -qi "nginx:1.26" "$F"; then
    echo "Error: $F does not mention nginx:1.26 - it is not the history output of revision 2"
    exit 1
fi

echo "Success: $F contains the revision 2 rollout history (nginx:1.26)"
exit 0
