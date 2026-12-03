#!/bin/bash

# Validate the values file exists and the release was installed with replicaCount 2 and service.port 8080

if [ ! -f /opt/course/1/blog-values.yaml ]; then
    echo "Error: values file /opt/course/1/blog-values.yaml does not exist"
    exit 1
fi

VALUES=$(helm get values blog -n q01 2>/dev/null)
if [ -z "$VALUES" ]; then
    echo "Error: could not read user-supplied values of release blog (was it installed with -f /opt/course/1/blog-values.yaml?)"
    exit 1
fi

if ! printf '%s\n' "$VALUES" | grep -Eq '^replicaCount:[[:space:]]*2[[:space:]]*$'; then
    echo "Error: the release values do not show replicaCount 2 (expected in /opt/course/1/blog-values.yaml)"
    exit 1
fi

if ! printf '%s\n' "$VALUES" | grep -Eq '^[[:space:]]*port:[[:space:]]*8080[[:space:]]*$'; then
    echo "Error: the release values do not show service.port 8080 (expected in /opt/course/1/blog-values.yaml)"
    exit 1
fi

echo "Success: /opt/course/1/blog-values.yaml exists and release blog runs with replicaCount 2 and service.port 8080"
exit 0
