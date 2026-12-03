#!/bin/bash

# Validate the kustomize base files are unchanged vs the setup baseline.

if [ ! -f /root/.ckx-baselines/q5-base.sha256 ]; then
    echo "Error: baseline hash file is missing (environment problem)"
    exit 1
fi

if ! sha256sum -c /root/.ckx-baselines/q5-base.sha256 > /dev/null 2>&1; then
    echo "Error: files under /opt/course/5/base were modified - the task says do NOT touch the base"
    exit 1
fi

echo "Success: the kustomize base is untouched"
exit 0
