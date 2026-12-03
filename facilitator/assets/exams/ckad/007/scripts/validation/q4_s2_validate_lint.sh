#!/bin/bash

# Validate helm lint passes on the packaged archive

TGZ=/opt/course/4/out/notes-0.3.0.tgz

if [ ! -f "$TGZ" ]; then
    echo "Error: $TGZ does not exist - nothing to lint"
    exit 1
fi

if helm lint "$TGZ" > /dev/null 2>&1; then
    echo "Success: helm lint passes on $TGZ"
    exit 0
fi
echo "Error: helm lint failed on $TGZ (run 'helm lint /opt/course/4/notes' to see what is wrong)"
exit 1
