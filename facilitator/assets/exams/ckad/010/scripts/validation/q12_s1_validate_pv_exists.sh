#!/bin/bash
# Check that PersistentVolume maple-project-mapleflower-pv exists

PV=maple-project-mapleflower-pv

if kubectl get pv $PV > /dev/null 2>&1; then
  echo "✅ PersistentVolume '$PV' exists"
  exit 0
else
  echo "❌ PersistentVolume '$PV' not found"
  exit 1
fi
