#!/bin/bash
# Check that /course/7/hpa.yaml adds a memory metric with averageUtilization
# 80 while keeping the cpu metric with 50

FILE=/course/7/hpa.yaml

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

MEMORY_OK=$(grep -A6 'name: memory' "$FILE" | grep -cE 'averageUtilization:[[:space:]]*80')
CPU_OK=$(grep -A6 'name: cpu' "$FILE" | grep -cE 'averageUtilization:[[:space:]]*50')

if [ "$MEMORY_OK" -ge 1 ] && [ "$CPU_OK" -ge 1 ]; then
  echo "✅ File '$FILE' has a memory metric with averageUtilization 80 and keeps cpu at 50"
  exit 0
else
  echo "❌ File '$FILE' should scale on memory with averageUtilization: 80 in addition to cpu with 50"
  exit 1
fi
