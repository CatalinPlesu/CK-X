#!/bin/bash
# Check that Deployment project-mapleflower in maple runs httpd:2-alpine and
# mounts the PVC at /tmp/project-data

NS=maple
DEPLOY=project-mapleflower

JSON=$(kubectl -n $NS get deploy $DEPLOY -o json 2> /dev/null)

if [ -z "$JSON" ]; then
  echo "❌ Deployment '$DEPLOY' not found in namespace '$NS'"
  exit 1
fi

IMAGE_OK=$(echo "$JSON" | jq -r '.spec.template.spec.containers[0].image == "httpd:2-alpine"')
VOLUME_OK=$(echo "$JSON" | jq -r '[.spec.template.spec.volumes[]? | select(.persistentVolumeClaim.claimName=="maple-project-mapleflower-pvc")] | length >= 1')
MOUNT_OK=$(echo "$JSON" | jq -r '[.spec.template.spec.containers[0].volumeMounts[]? | select(.mountPath=="/tmp/project-data")] | length >= 1')

READY=""
for i in $(seq 1 20); do
  READY=$(kubectl -n $NS get deploy $DEPLOY -o jsonpath='{.status.readyReplicas}' 2> /dev/null)
  [ "$READY" = "1" ] && break
  sleep 3
done

if [ "$IMAGE_OK" = "true" ] && [ "$VOLUME_OK" = "true" ] && [ "$MOUNT_OK" = "true" ] && [ "$READY" = "1" ]; then
  echo "✅ Deployment '$DEPLOY' runs httpd:2-alpine with the PVC mounted at /tmp/project-data"
  exit 0
else
  echo "❌ Deployment '$DEPLOY' should run httpd:2-alpine, mount PVC 'maple-project-mapleflower-pvc' at /tmp/project-data and be ready (image ok: $IMAGE_OK, volume ok: $VOLUME_OK, mount ok: $MOUNT_OK, ready: '${READY:-0}')"
  exit 1
fi
