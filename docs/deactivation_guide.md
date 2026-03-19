# Guia de Desativação Manual de Replicação

Se você deseja transformar o servidor de réplica (`ssh.example.com`) em uma máquina independente, siga os passos abaixo para cada banco de dados.

> [!WARNING]
> Após realizar estes passos manualmente, certifique-se de remover o host do grupo `[replica]` no seu arquivo [inventory/hosts.ini](file:///home/giovane-miranda/workspace/infra/server-ubuntu/inventory/hosts.ini). Caso contrário, ao rodar os playbooks de automação novamente, a replicação poderá ser reativada.

## 1. PostgreSQL
O PostgreSQL entra em modo de réplica quando encontra um arquivo chamado `standby.signal`. Para desativar:

```bash
# No host replica:
sudo rm /opt/data/postgres/standby.signal
sudo docker restart postgres-db
```
*O banco deixará de ser "read-only" e passará a aceitar escritas de forma independente.*

## 2. MariaDB
Para o MariaDB, precisamos dizer ao serviço para esquecer as configurações do mestre:

```bash
# No host replica:
docker exec -it mariadb-db mysql -u root -pyour-company -e "STOP SLAVE; RESET SLAVE ALL;"
```
*Isso remove os logs de relay e a conexão com o IP do mestre.*

## 3. MongoDB
O MongoDB no seu setup hoje é configurado pelo arquivo [docker-compose.yml](file:///home/giovane-miranda/workspace/infra/server-ubuntu/app-example/docker-compose.yml). Para desativar a replicação, precisamos remover os parâmetros que ativam o "Replica Set".

### Passo a Passo Manual no Servidor:
1. Acesse a pasta: `cd /opt/infra/databases`
2. Abra o arquivo: `sudo nano docker-compose.yml`
3. Na seção do `mongodb`, altere a linha `command` para:
   ```yaml
   command: ["mongod", "--bind_ip_all"]
   ```
   *(Remova o `--replSet rs0` e o `--keyFile ...`)*
4. Na seção `mongo-express`, altere a `ME_CONFIG_MONGODB_URL` para:
   ```yaml
   ME_CONFIG_MONGODB_URL: mongodb://${MONGO_ROOT_USER:-admin}:${MONGO_ROOT_PASSWORD:-your-company}@mongodb:27017/
   ```
   *(Remova o `?replicaSet=rs0` do final)*
5. Salve e reinicie: `docker compose up -d --force-recreate`

---

### Ou use este comando automático (Rápido):
```bash
cd /opt/infra/databases && \
sed -i 's/--replSet rs0 //g' docker-compose.yml && \
sed -i 's/--keyFile [^ ]* //g' docker-compose.yml && \
sed -i 's/?replicaSet=rs0//g' docker-compose.yml && \
docker compose up -d --force-recreate
```

## 4. Redis
O Redis é o mais simples de desvincular:

```bash
# No host replica:
docker exec -it redis-db redis-cli -a your-company replicaof no one
```

---

## 💡 O jeito Permanente (Ansible)
Para garantir que a replicação não volte na próxima execução do script:

1. Abra o arquivo [inventory/hosts.ini](file:///home/giovane-miranda/workspace/infra/server-ubuntu/inventory/hosts.ini).
2. Mova o servidor `ssh.example.com` para fora do grupo `[replica]`. você pode criar um novo grupo como `[standalone]` ou apenas deixá-lo no grupo `[ubuntu]`.
3. Rode o setup novamente se necessário, mas evite rodar o [playbooks/setup_replication.yml](file:///home/giovane-miranda/workspace/infra/server-ubuntu/playbooks/setup_replication.yml).
