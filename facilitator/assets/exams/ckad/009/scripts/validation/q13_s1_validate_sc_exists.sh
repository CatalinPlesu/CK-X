#!/bin/bash
# Check that StorageClass moon-retain exists

SC=moon-retain

if kubectl get storageclass $SC &> /dev/null; then
  echo "✅ StorageClass '$SC' exists"
  exit 0
else
  echo "❌ StorageClass '$SC' not found"
  exit 1
fi
