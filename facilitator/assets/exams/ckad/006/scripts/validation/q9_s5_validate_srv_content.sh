#!/bin/bash

# Validate the SRV output references the db-ss pods.
# Deliberately lenient about the record format: busybox nslookup prints the SRV
# answer as "service =" lines (or a plain Name/Address block), so we grep for
# db-ss references rather than strict SRV syntax.

OUT="/opt/course/9/srv.txt"
if [ -f "$OUT" ] && grep -qi 'db-ss' "$OUT" && grep -qiE 'SRV|service *=|_http\._tcp|Address' "$OUT"; then
    echo "Success: output references the db-ss pods with an SRV resolution"
    exit 0
else
    echo "Error: /opt/course/9/srv.txt does not reference the db-ss pods"
    exit 1
fi
