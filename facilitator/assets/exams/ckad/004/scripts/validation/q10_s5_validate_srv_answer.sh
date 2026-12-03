#!/bin/bash

# Validate an actual SRV record was returned

OUT="/opt/course/10/srv.txt"
if [ -f "$OUT" ] && grep -q '_http._tcp' "$OUT"; then
    echo "Success: output contains the SRV record"
    exit 0
else
    echo "Error: output has no _http._tcp SRV record (was the service port named?)"
    exit 1
fi
