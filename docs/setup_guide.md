# Guia de Configuração (Passo a Passo) 🚀

Este guia detalha o processo de provisionamento de novos servidores e configuração da replicação.

## 1. Preparação das VMs 💻

1. **Instalação do Ubuntu**: Instale o Ubuntu Server nas VMs, garantindo que o `OpenSSH Server` esteja habilitado.
2. **Configuração de IP Estático**:
   - Copie o script de configuração de IP estático.
   - Dê permissão de execução: `chmod +x <script>`.
   - Execute o script para definir o IP fixo desejado.
3. **Acesso SSH**:
   - Copie sua chave pública para o servidor: `ssh-copy-id -p <porta> <usuario>@<ip>`.

## 2. Ajustes de Infraestrutura 🛠️

1. **Espaço em Disco**:
   Se a partição LVM não estiver usando todo o espaço do disco virtual, execute:
   ```bash
   sudo pvresize /dev/vda3
   sudo lvextend -l +100%FREE /dev/ubuntu-vg/ubuntu-lv
   sudo resize2fs /dev/ubuntu-vg/ubuntu-lv
   ```
2. **Configuração do Ansible**:
   - No arquivo `inventory/hosts.ini`, ajuste as portas SSH e IPs se necessário.
   - No arquivo `inventory/group_vars/all.yml`, revise as variáveis globais (domínio, senhas, certificados).
   - **Cloudflare**: Garanta que as variáveis `cloudflare_cert` e `cloudflare_key` estejam definidas corretamente (ou os certificados deployados em `/opt/infra/nginx/certs/`).

## 3. Deployment 🚀

1. **Setup Inicial**: Execute o playbook principal para configurar o ambiente (Docker, Nginx, Bancos, Monitoring):
   ```bash
   ansible-playbook playbooks/setup_server.yml -i inventory/hosts.ini
   ```
2. **Configuração de Replicação**: Após ambos os servidores estarem prontos, configure a replicação:
   ```bash
   ansible-playbook playbooks/setup_replication.yml -i inventory/hosts.ini
   ```

## 4. Testes de Replicação ✅

Para validar se os dados estão sincronizando entre o **Server 01 (Master)** e o **Server 02 (Replica)**, siga os passos abaixo:

### MongoDB

```bash
docker exec -it sys_db_mongodb mongo -u your-company -p 'your-company' --authenticationDatabase admin your-company --eval "rs.secondaryOk(); db.test_replication.find().pretty()"


```

### PostgreSQL

```bash
docker exec -it sys_db_postgres psql -U your-company -d your-company -c "SELECT * FROM test_replication"
```

### MariaDB

```bash
docker exec -it sys_db_mariadb mysql -u your-company -p'your-company' your-company -e "SELECT * FROM test_replication;"
```

### Redis

```bash
docker exec -it sys_db_redis redis-cli
# No CLI:
auth your-company
GET last_replication_test
```

---

**Próximos Passos**: Configurar os IPs no Cloudflare e iniciar o deploy das aplicações finais.
