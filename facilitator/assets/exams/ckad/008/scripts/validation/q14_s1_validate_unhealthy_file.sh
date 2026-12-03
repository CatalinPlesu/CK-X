#!/bin/bash

# Validate the triage output: exactly the two broken-probe pods.

F="/opt/course/14/out/unhealthy.txt"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

if ! grep -qx "qa/probe-bad-1" "$F"; then
    echo "Error: $F does not list qa/probe-bad-1"
    exit 1
fi
if ! grep -qx "production/probe-bad-2" "$F"; then
    echo "Error: $F does not list production/probe-bad-2"
    exit 1
fi
if grep -q "probe-ok" "$F"; then
    echo "Error: $F lists healthy probe-ok pods - only failing liveness probes belong here"
    exit 1
fi

echo "Success: $F lists exactly the two failing-liveness-probe pods"
exit 0
