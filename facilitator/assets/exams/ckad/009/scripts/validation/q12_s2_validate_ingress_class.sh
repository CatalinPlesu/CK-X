#!/bin/bash
# Check that Ingress titan-ing uses IngressClass traefik

NS=titan
ING=titan-ing

CLASS=$(kubectl -n $NS get ingress $ING -o jsonpath='{.spec.ingressClassName}' 2> /dev/null)

if [ "$CLASS" = "traefik" ]; then
  echo "✅ Ingress '$ING' uses IngressClass 'traefik'"
  exit 0
else
  echo "❌ Ingress '$ING' should use IngressClass 'traefik' (got: '${CLASS:-not set}')"
  exit 1
fi
