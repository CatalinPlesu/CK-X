#!/bin/bash
# Check that the container of Pod secret-handler in willow has the env vars
# SECRET1_USER=test and SECRET1_PASS=pwd from Secret secret1

NS=willow
POD=secret-handler

ENV_OUT=$(kubectl -n $NS exec $POD -- env 2> /dev/null)

if echo "$ENV_OUT" | grep -q '^SECRET1_USER=test$' && echo "$ENV_OUT" | grep -q '^SECRET1_PASS=pwd$'; then
  echo "✅ Container has SECRET1_USER=test and SECRET1_PASS=pwd"
  exit 0
else
  echo "❌ Container should expose SECRET1_USER=test and SECRET1_PASS=pwd from Secret secret1"
  exit 1
fi
