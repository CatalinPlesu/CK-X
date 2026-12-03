#!/bin/bash
# A leftover HPA in cherry would pre-complete Question 7.
set -e
kubectl -n cherry delete hpa hpa-cherry --ignore-not-found=true > /dev/null 2>&1 || true
