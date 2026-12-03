#!/bin/bash
# Check that ConfigMap configmap-web-moon-html contains the content of
# /course/15/web-moon.html under data key index.html

NS=moon
CM=configmap-web-moon-html
FILE=/course/15/web-moon.html

if [ ! -f "$FILE" ]; then
  echo "❌ Reference file '$FILE' not found"
  exit 1
fi

CONTENT=$(kubectl -n $NS get configmap $CM -o jsonpath='{.data.index\.html}' 2> /dev/null)

if [ -z "$CONTENT" ]; then
  echo "❌ ConfigMap '$CM' has no data key 'index.html'"
  exit 1
fi

if diff <(printf '%s\n' "$CONTENT") <(cat "$FILE") > /dev/null 2>&1; then
  echo "✅ ConfigMap '$CM' key 'index.html' matches /course/15/web-moon.html"
  exit 0
else
  echo "❌ ConfigMap '$CM' key 'index.html' does not match the content of /course/15/web-moon.html"
  exit 1
fi
