#!/usr/bin/env bash
# Связывает группы пользователей с ролями
set -euo pipefail
cd "$(dirname "$0")"

kubectl apply -f manifests/cluster-role-bindings.yaml -f manifests/domain-role-bindings.yaml
