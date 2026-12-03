#!/bin/bash
# Check that a docker container named sun-cipher is running

if docker ps --format '{{.Names}}' | grep -qx 'sun-cipher'; then
  echo "✅ Docker container 'sun-cipher' is running"
  exit 0
else
  echo "❌ Docker container 'sun-cipher' is not running"
  exit 1
fi
