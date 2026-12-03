#!/bin/bash
# Question 6 needs pod6 absent, default is shared and not recreated.
set -e
kubectl -n default delete pod pod6 --ignore-not-found=true --force --grace-period=0 > /dev/null 2>&1 || true
