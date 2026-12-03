#!/bin/bash

# Validate the logger sidecar keeps appending dates to /data/ticks.log.

C1=$(kubectl exec web -n q03 -c logger -- sh -c 'wc -l < /data/ticks.log' 2> /dev/null) || C1=""
if [ -z "$C1" ] || [ "$C1" -lt 2 ] 2> /dev/null; then
    echo "Error: /data/ticks.log missing or has fewer than 2 lines in the logger container"
    exit 1
fi

sleep 5
C2=$(kubectl exec web -n q03 -c logger -- sh -c 'wc -l < /data/ticks.log' 2> /dev/null) || C2="$C1"
if [ "${C2:-0}" -le "${C1}" ] 2> /dev/null; then
    echo "Error: /data/ticks.log is not growing - the logger sidecar is not appending"
    exit 1
fi

echo "Success: logger sidecar appends dates to /data/ticks.log ($C1 -> $C2 lines)"
exit 0
