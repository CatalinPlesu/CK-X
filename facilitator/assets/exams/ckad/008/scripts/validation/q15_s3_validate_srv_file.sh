#!/bin/bash

# Validate the captured SRV output shows stable pod names or the FQDN.

F="/opt/course/15/out/q15-srv.txt"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

if ! grep -qi "SRV" "$F"; then
    echo "Error: $F does not contain an SRV lookup result"
    exit 1
fi

if grep -qE "_http._tcp.*\.(default|kube-system|q[0-9]{2})" "$F" && ! grep -q "backend.q15" "$F"; then
    echo "Error: $F references a different namespace - run the lookup for backend.q15.svc.cluster.local"
    exit 1
fi

if grep -qE "10-244-[0-9]+-[0-9]+\." "$F"; then
    echo "Error: $F contains IP-form SRV names - wait for Ready endpoints and capture stable names"
    exit 1
fi

if grep -qiE "backend-[a-z0-9]+\.backend\.q15\.svc|backend\.q15\.svc\.cluster\.local" "$F"; then
    echo "Success: $F contains stable SRV records for the headless service"
    exit 0
fi

echo "Error: $F has no stable pod names and no backend.q15.svc.cluster.local FQDN"
exit 1
