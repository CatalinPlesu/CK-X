#!/bin/bash
# Check that /course/1/namespaces exists and contains all namespaces

FILE=/course/1/namespaces

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

MISSING=""
for ns in $(kubectl get namespaces -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}'); do
  if ! grep -qw "$ns" "$FILE"; then
    MISSING="$MISSING $ns"
  fi
done

if [ -z "$MISSING" ]; then
  echo "✅ File '$FILE' contains all namespaces"
  exit 0
else
  echo "❌ File '$FILE' is missing namespaces:$MISSING"
  exit 1
fi
