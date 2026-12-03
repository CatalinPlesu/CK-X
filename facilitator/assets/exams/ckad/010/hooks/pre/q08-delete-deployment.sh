#!/bin/bash
# Rollback history must start fresh at revision 1.
set -e
kubectl -n aspen delete deployment api-new-c32 --ignore-not-found=true --timeout=60s > /dev/null 2>&1 || true
