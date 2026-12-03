#!/bin/bash

# Validate the greeting is templated: rendering with --set greeting=zzz must show zzz

TGZ=/opt/course/4/out/notes-0.3.0.tgz

if [ ! -f "$TGZ" ]; then
    echo "Error: $TGZ does not exist"
    exit 1
fi

RENDER=$(helm template x "$TGZ" --set greeting=zzz 2>/dev/null)
if [ -z "$RENDER" ]; then
    echo "Error: 'helm template x $TGZ --set greeting=zzz' produced no output"
    exit 1
fi

if printf '%s\n' "$RENDER" | grep -q 'kind: ConfigMap' \
    && printf '%s\n' "$RENDER" | grep -Eq '^[[:space:]]*greeting:[[:space:]]*\"?zzz\"?[[:space:]]*$'; then
    echo "Success: rendering with --set greeting=zzz shows a ConfigMap with greeting zzz (the value is templated)"
    exit 0
fi
echo "Error: the rendered output has no ConfigMap with greeting zzz (is the greeting read from .Values.greeting rather than hard-coded?)"
exit 1
