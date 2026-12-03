#!/bin/bash
# Check that the image was built with the correct tag

IMAGE=localhost:5000/sun-cipher:v1

if docker image inspect "$IMAGE" &> /dev/null; then
  echo "✅ Docker image '$IMAGE' exists"
  exit 0
else
  echo "❌ Docker image '$IMAGE' not found"
  exit 1
fi
