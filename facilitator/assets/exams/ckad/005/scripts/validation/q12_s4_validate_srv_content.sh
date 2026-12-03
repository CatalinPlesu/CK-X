#!/bin/bash

# Validate the SRV lookup output names the service and shows the SRV record

OUT="/opt/course/12/srv.txt"
if [ -f "$OUT" ] && grep -q 'beacon-headless' "$OUT" && grep -qiE 'SRV|service *=|_http\._tcp' "$OUT"; then
    echo "Success: output references beacon-headless with an SRV record"
    exit 0
else
    echo "Error: output has no SRV record for beacon-headless"
    exit 1
fi
