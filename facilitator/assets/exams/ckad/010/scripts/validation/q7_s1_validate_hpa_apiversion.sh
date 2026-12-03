#!/bin/bash
# Check that /course/7/hpa.yaml uses apiVersion autoscaling/v2

FILE=/course/7/hpa.yaml

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

if grep -qE '^apiVersion:[[:space:]]*autoscaling/v2[[:space:]]*$' "$FILE"; then
  echo "✅ File '$FILE' uses apiVersion autoscaling/v2"
  exit 0
else
  echo "❌ File '$FILE' should use apiVersion 'autoscaling/v2'"
  grep '^apiVersion' "$FILE" || true
  exit 1
fi
