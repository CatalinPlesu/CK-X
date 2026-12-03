#!/bin/bash

# Validate the chart scaffold
CHART="/opt/course/7/my-app"
if [ -f "$CHART/Chart.yaml" ] && [ -d "$CHART/templates" ]; then
    echo "Success: chart scaffold present at $CHART"
    exit 0
else
    echo "Error: chart scaffold missing at $CHART (need Chart.yaml and templates/)"
    exit 1
fi
