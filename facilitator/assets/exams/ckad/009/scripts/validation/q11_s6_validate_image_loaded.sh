#!/bin/bash
# Check that image sun-static:v1 was loaded from the archive

IMAGE=sun-static:v1

if docker image inspect "$IMAGE" &> /dev/null; then
  echo "✅ Docker image '$IMAGE' exists (loaded from archive)"
  exit 0
else
  echo "❌ Docker image '$IMAGE' not found (tip: docker load -i /course/11/container.tar.gz)"
  exit 1
fi
