#!/bin/bash

# Validate /opt/course/12/Dockerfile is a multi-stage build:
# at least two FROM stages and the first FROM declares an AS alias

DF="/opt/course/12/Dockerfile"
if [ ! -f "$DF" ]; then
    echo "Error: /opt/course/12/Dockerfile does not exist"
    exit 1
fi

STAGES=$(grep -cE '^[[:space:]]*FROM[[:space:]]' "$DF" 2>/dev/null)
FIRST_FROM=$(grep -E '^[[:space:]]*FROM[[:space:]]' "$DF" 2>/dev/null | head -1)

if [ "${STAGES:-0}" -lt 2 ] 2>/dev/null; then
    echo "Error: Dockerfile has $STAGES FROM stage(s); a multi-stage build needs at least 2"
    exit 1
fi
if ! printf '%s' "$FIRST_FROM" | grep -qiE 'AS[[:space:]]+[A-Za-z0-9_-]+'; then
    echo "Error: the first FROM stage does not declare an AS alias (line: $FIRST_FROM)"
    exit 1
fi

echo "Success: Dockerfile is a multi-stage build with $STAGES stages and a named builder"
exit 0
