#!/bin/bash
# Check that path /app1 of Ingress titan-ing routes to service app1 on port 80

NS=titan
ING=titan-ing

RESULT=$(kubectl -n $NS get ingress $ING -o json 2> /dev/null | jq -r '[.spec.rules[]?.http.paths[]? | select(.path=="/app1" and .pathType=="Prefix" and .backend.service.name=="app1" and .backend.service.port.number==80)] | length')

if [ "$RESULT" -ge 1 ] 2> /dev/null; then
  echo "✅ Path /app1 routes to service 'app1' on port 80"
  exit 0
else
  echo "❌ Path /app1 should route (Prefix) to service 'app1' on port 80"
  exit 1
fi
