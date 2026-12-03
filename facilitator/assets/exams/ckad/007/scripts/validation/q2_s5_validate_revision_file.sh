#!/bin/bash

# Validate the answer file contains exactly the number of the newest healthy revision

FILE=/opt/course/2/out/q02-revision.txt

if [ ! -f "$FILE" ]; then
    echo "Error: file $FILE does not exist (save the rollback revision number there)"
    exit 1
fi

VALUE=$(tr -d '[:space:]' < "$FILE")

if [ "$VALUE" = "2" ]; then
    echo "Success: $FILE contains the correct rollback revision"
    exit 0
fi
echo "Error: $FILE contains '$VALUE'; expected the number of the newest healthy revision"
exit 1
