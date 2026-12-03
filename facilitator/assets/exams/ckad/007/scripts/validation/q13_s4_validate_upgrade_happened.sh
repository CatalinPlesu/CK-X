#!/bin/bash

# Validate the upgrade actually happened: revision 2 user-supplied values
# show image.tag v2 (plain helm text output parsing)

if ! helm list -n q13 2>/dev/null | grep -q web; then
    echo "Error: helm release 'web' not found in namespace q13"
    exit 1
fi

VALUES=$(helm get values web --revision 2 -n q13 2>/dev/null)
if printf '%s\n' "$VALUES" | grep -Eq '^[[:space:]]*tag:[[:space:]]*v2[[:space:]]*$'; then
    echo "Success: revision 2 values show image.tag v2"
    exit 0
else
    echo "Error: 'helm get values web --revision 2 -n q13' does not show image.tag v2 (output: $(printf '%s' "$VALUES" | tr '\n' ' '))"
    exit 1
fi
