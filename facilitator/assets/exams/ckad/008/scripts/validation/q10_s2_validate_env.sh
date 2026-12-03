#!/bin/bash

# Validate the tokens pod exposes API_KEY from the secret.

sleep 15

VAL=$(kubectl exec tokens -n q10 -- printenv API_KEY 2> /dev/null)
if [ "$VAL" != "LmLHbYhsgWZwNifiqaRorH8T" ]; then
    echo "Error: API_KEY inside pod tokens is '$VAL', expected the secret literal"
    exit 1
fi

echo "Success: pod tokens exposes API_KEY from the secret"
exit 0
