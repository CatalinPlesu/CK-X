#!/bin/bash

# Validate that the helm chart scaffold exists at /opt/course/4/my-app

CHART="/opt/course/4/my-app"

if [ -f "$CHART/Chart.yaml" ] && [ -f "$CHART/values.yaml" ]; then
    echo "Success: chart scaffold exists at $CHART (Chart.yaml + values.yaml)"
    exit 0
else
    echo "Error: chart scaffold incomplete at $CHART (need Chart.yaml and values.yaml)"
    exit 1
fi
