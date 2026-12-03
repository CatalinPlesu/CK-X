#!/bin/bash

# Validate the packaged archive exists and declares name notes, version 0.3.0, appVersion 2.0

TGZ=/opt/course/4/out/notes-0.3.0.tgz

if [ ! -f "$TGZ" ]; then
    echo "Error: $TGZ does not exist (set version 0.3.0 in Chart.yaml, then 'helm package /opt/course/4/notes -d /opt/course/4/out')"
    exit 1
fi

CHART=$(helm show chart "$TGZ" 2>/dev/null)
if [ -z "$CHART" ]; then
    echo "Error: could not read chart metadata from $TGZ"
    exit 1
fi

FAIL=0
printf '%s\n' "$CHART" | grep -Eq '^name:[[:space:]]*notes[[:space:]]*$' \
    || { echo "Error: the chart in the archive is not named notes"; FAIL=1; }
printf '%s\n' "$CHART" | grep -Eq '^version:[[:space:]]*0\.3\.0[[:space:]]*$' \
    || { echo "Error: the chart version in the archive is not 0.3.0"; FAIL=1; }
printf '%s\n' "$CHART" | grep -Eq '^appVersion:[[:space:]]*\"?2\.0\"?[[:space:]]*$' \
    || { echo "Error: the appVersion in the archive is not 2.0"; FAIL=1; }

if [ "$FAIL" -eq 0 ]; then
    echo "Success: $TGZ exists and declares name notes, version 0.3.0, appVersion 2.0"
    exit 0
fi
exit 1
