#!/usr/bin/env bash
# Создаёт пользователей по сертификатам X.509: CN — имя, O — группа.
# Сертификат подписывает кластер через CSR API. Запускать под администратором кластера.
set -euo pipefail
export MSYS_NO_PATHCONV=1   # для Git Bash на Windows: не превращать "/CN=..." в путь
cd "$(dirname "$0")"
mkdir -p users              # ключи и сертификаты, в Git не попадают
CLUSTER="$(kubectl config view --minify -o jsonpath='{.clusters[0].name}')"

# пользователь:группа
for entry in product-owner:viewers ib-specialist:security; do
  user="${entry%%:*}"; group="${entry#*:}"

  openssl genrsa -out "users/$user.key" 2048 2>/dev/null
  openssl req -new -key "users/$user.key" -subj "/CN=$user/O=$group" -out "users/$user.csr"

  kubectl delete csr "$user" --ignore-not-found >/dev/null
  sed -e "s|USER_NAME|$user|" -e "s|CSR_BASE64|$(base64 < "users/$user.csr" | tr -d '\n')|" \
    manifests/csr-template.yaml | kubectl apply -f - >/dev/null
  kubectl certificate approve "$user" >/dev/null

  for _ in $(seq 30); do
    cert="$(kubectl get csr "$user" -o jsonpath='{.status.certificate}')"
    [ -n "$cert" ] && break || sleep 1
  done
  echo "$cert" | base64 -d > "users/$user.crt"

  kubectl config set-credentials "$user" --client-certificate="users/$user.crt" \
    --client-key="users/$user.key" --embed-certs=true >/dev/null
  kubectl config set-context "$user" --cluster="$CLUSTER" --user="$user" >/dev/null
  echo "Пользователь $user, группа $group, контекст $user"
done
