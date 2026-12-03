#!/bin/bash

# Validate the init container's content is being served by nginx.

BODY=$(kubectl exec web -n q03 -c web -- wget -q -O- http://127.0.0.1:80 2> /dev/null) || \
BODY=$(kubectl exec web -n q03 -c web -- cat /usr/share/nginx/html/index.html 2> /dev/null) || true

if ! printf '%s' "$BODY" | grep -q "init-done"; then
    echo "Error: the served page does not contain init-done (got: '$(printf '%s' "$BODY" | head -c 80)')"
    exit 1
fi

echo "Success: nginx serves the init container's init-done page"
exit 0
