# Ролевая модель доступа к Kubernetes

Права выдаются группам. Группа пользователя записана в поле `O` его сертификата.
Каждый домен работает в своём namespace: `sales`, `housing` (ЖКУ), `finance`, `data`.

| Роль | Права роли | Группы пользователей |
| --- | --- | --- |
| `cluster-viewer` | ClusterRole. Просмотр всего кластера, кроме секретов | `viewers` — владельцы продукта и бизнес-аналитики; `devops` |
| `cluster-configurator` | ClusterRole. Настройка кластера: namespace, узлы, хранилища, квоты, лимиты, сетевые политики, CRD. Без секретов и RBAC | `devops` — DevOps-инженеры |
| `cluster-admin` | Встроенная ClusterRole. Любые действия, включая секреты и RBAC | `platform-admins` — руководитель эксплуатации |
| `security-auditor` | ClusterRole. Просмотр всего, включая секреты. Без изменений | `security` — специалист по ИБ |
| `developer` | Role в каждом домене. Управление приложениями домена: поды, деплойменты, сервисы, конфигурации, задачи, Ingress, логи. Без секретов и `exec` | `<домен>-developers` — разработчики; `<домен>-ops` |
| `ops` | Role в каждом домене, дополняет `developer`: секреты, `exec`, проброс портов | `<домен>-ops` — инженеры по эксплуатации |

* Секреты видят только привилегированные группы: `platform-admins`, `security` и `<домен>-ops` в своём домене.
* Команда одного домена не видит ресурсы другого домена.
* Специалист по ИБ видит весь кластер, даже если команды не сообщили ему об изменениях.

## Запуск и проверка

Скрипты применяют манифесты из папки `manifests`. Пользователи: `product-owner` (группа `viewers`) и `ib-specialist` (группа `security`).

```bash
minikube start --driver=docker --cni=calico
./create-users.sh
./create-roles.sh
./create-bindings.sh

kubectl --context=product-owner get pods -A       # разрешено
kubectl --context=product-owner get secrets -A    # запрещено
kubectl --context=ib-specialist get secrets -A    # разрешено
kubectl --context=ib-specialist delete secret -n kube-system <имя>   # запрещено
```

Проверено в Minikube с Kubernetes v1.37.0.
