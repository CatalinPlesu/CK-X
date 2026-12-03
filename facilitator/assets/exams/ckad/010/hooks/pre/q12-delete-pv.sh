#!/bin/bash
# The PV is cluster-scoped and must exist exactly as manifested.
set -e
kubectl delete pv maple-project-mapleflower-pv --ignore-not-found=true --timeout=30s > /dev/null 2>&1 || true
