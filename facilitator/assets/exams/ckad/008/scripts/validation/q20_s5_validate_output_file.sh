#!/bin/bash

# Validate the kubectl get widgets capture shows the SIZE column.

F="/opt/course/20/out/widgets.txt"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

if ! grep -q "SIZE" "$F"; then
    echo "Error: $F has no SIZE column - the printer column must show in kubectl get widgets"
    exit 1
fi

if ! printf '%s\n' "$(cat "$F")" | awk '$1=="w1" && $2=="alpha" && $3==5{f=1} $1=="w2" && $2=="beta" && $3==3{t=1} END{exit !(f&&t)}'; then
    echo "Error: $F does not show w1/alpha/5 and w2/beta/3 rows"
    exit 1
fi

echo "Success: $F lists both widgets with the SIZE column (5 and 3)"
exit 0
