#!/usr/bin/env bash
# Создаёт namespace доменов, кластерные роли и роли доменов
set -euo pipefail
cd "$(dirname "$0")"

kubectl apply -f manifests/namespaces.yaml -f manifests/cluster-roles.yaml
for ns in sales housing finance data; do
  kubectl apply -n "$ns" -f manifests/domain-roles.yaml
done
