#!/bin/bash
# Check that /course/14/secret-handler-new.yaml exists, exposes SECRET1_USER
# and SECRET1_PASS via secretKeyRef from secret1, and mounts secret2 at
# /tmp/secret2

FILE=/course/14/secret-handler-new.yaml

if [ ! -f "$FILE" ]; then
  echo "❌ File '$FILE' not found"
  exit 1
fi

USER_OK=$(grep -A6 'name: SECRET1_USER' "$FILE" | grep -c 'secretKeyRef:')
USER_KEY=$(grep -A8 'name: SECRET1_USER' "$FILE" | grep -cE 'name: secret1|key: user')
PASS_OK=$(grep -A6 'name: SECRET1_PASS' "$FILE" | grep -c 'secretKeyRef:')
PASS_KEY=$(grep -A8 'name: SECRET1_PASS' "$FILE" | grep -cE 'name: secret1|key: pass')
VOLUME_OK=$(grep -cE 'secretName:[[:space:]]*secret2' "$FILE")
MOUNT_OK=$(grep -cE 'mountPath:[[:space:]]*/tmp/secret2([[:space:]]|$)' "$FILE")

if [ "$USER_OK" -ge 1 ] && [ "$USER_KEY" -ge 2 ] && [ "$PASS_OK" -ge 1 ] && [ "$PASS_KEY" -ge 2 ]    && [ "$VOLUME_OK" -ge 1 ] && [ "$MOUNT_OK" -ge 1 ]; then
  echo "✅ File '$FILE' adds the secret env vars and the secret2 mount"
  exit 0
else
  echo "❌ File '$FILE' should expose SECRET1_USER/SECRET1_PASS via valueFrom.secretKeyRef (secret1, keys user/pass) and mount Secret secret2 at /tmp/secret2 (env user ok: $USER_OK, env keys ok: $USER_KEY, env pass ok: $PASS_OK, pass keys ok: $PASS_KEY, volume ok: $VOLUME_OK, mount ok: $MOUNT_OK)"
  exit 1
fi
