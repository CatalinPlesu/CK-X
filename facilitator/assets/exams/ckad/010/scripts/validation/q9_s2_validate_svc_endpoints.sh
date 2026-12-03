#!/bin/bash
# Check that Service manager-api-svc in pine has endpoints that match the
# Pods of Deployment manager-api-deployment

NS=pine
SVC=manager-api-svc

ENDPOINT_IPS=""
for i in $(seq 1 15); do
  ENDPOINT_IPS=$(kubectl -n $NS get endpointslice -l kubernetes.io/service-name=$SVC -o json 2> /dev/null \
    | jq -r '[.items[].endpoints[]?.address] | join(" ")')
  [ -n "$ENDPOINT_IPS" ] && break
  sleep 2
done

if [ -z "$ENDPOINT_IPS" ]; then
  echo "❌ Service '$SVC' has no endpoints. Its selector should match the Pods of Deployment 'manager-api-deployment' (they carry label id=manager-api-pod)"
  exit 1
fi

POD_IPS=$(kubectl -n $NS get pod -l app=manager-api -o json 2> /dev/null | jq -r '[.items[].status.podIP] | join(" ")')

MATCH=0
for ip in $ENDPOINT_IPS; do
  if echo " $POD_IPS " | grep -q " $ip "; then
    MATCH=$((MATCH+1))
  fi
done

if [ "$MATCH" -ge 1 ] && [ "$MATCH" -eq "$(echo $ENDPOINT_IPS | wc -w)" ]; then
  echo "✅ Service '$SVC' has $MATCH endpoint(s) matching the Deployment Pods: $ENDPOINT_IPS"
  exit 0
else
  echo "❌ Service '$SVC' endpoints ($ENDPOINT_IPS) do not match the Deployment Pods ($POD_IPS)"
  exit 1
fi
