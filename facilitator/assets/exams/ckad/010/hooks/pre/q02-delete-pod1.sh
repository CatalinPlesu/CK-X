#!/bin/bash
# Question 2 needs pod1 absent, default is shared and not recreated.
set -e
kubectl -n default delete pod pod1 --ignore-not-found=true --force --grace-period=0 > /dev/null 2>&1 || true
