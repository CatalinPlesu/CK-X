#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 1: workspace for the namespaces list

mkdir -p /course/1
# remove stale output from a previous run
rm -f /course/1/namespaces

echo "Setup complete for Question 1: /course/1 ready"
exit 0
