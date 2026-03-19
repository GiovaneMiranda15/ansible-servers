# Detalhes Arquiteturais e Operacionais 🏗️🛠️

Este documento detalha o funcionamento interno de cada componente da stack Company Infrastructure, focado em alta disponibilidade, segurança e replicação entre a VM **primary** e VM **replica**.

---

## 0. Topologia Visual da Infraestrutura 🌐

Abaixo está o diagrama de como as 3 VMs e os ambientes de rede se conectam:

```mermaid
graph TD
    User((Usuário Final)) -->|HTTPS| LB[Azure Load Balancer / Nginx]
    
    subgraph "Ambiente de Produção (HA)"
        LB --> VM_Primary[VM Primary]
        LB --> VM_Replica[VM Replica]
        VM_Primary <-->|Sincronização| VM_Replica
    end

    subgraph "Ambiente de Staging / Dev"
        LB_Dev[Acesso Interno / Dev] --> VM_Standalone[VM Standalone]
    end

    style VM_Primary fill:#f96,stroke:#333,stroke-width:2px
    style VM_Replica fill:#f96,stroke:#333,stroke-width:2px
    style VM_Standalone fill:#69f,stroke:#333,stroke-width:2px
```

---

## 1. Configuração de Bancos e Replicação 🗄️

### PostgreSQL 16
*   **Modo:** Streaming Replication (Hot Standby).
*   **Verificação (Slave):**
    ```bash
    docker exec -it postgres-db psql -U admin -d postgres -c "SELECT * FROM pg_stat_wal_receiver;"
    ```

### MariaDB 10.11
*   **Modo:** Master-Slave GTID Replication.
*   **Verificação (Slave):**
    ```bash
    docker exec -it mariadb-db mysql -u root -p -e "SHOW SLAVE STATUS\G"
    ```
    *Dica: Olhe para `Slave_IO_Running: Yes` e `Slave_SQL_Running: Yes`.*

### Redis 7.2
*   **Modo:** Replication (Master-Replica).
*   **Verificação (Slave):**
    ```bash
    docker exec -it redis-db redis-cli -a <senha> INFO replication
    ```

### MongoDB 7.0
*   **Modo:** Replica Set (`rs0`).
*   **Verificação (Primary/Slave):**
    ```bash
    docker exec -it mongodb-db mongosh -u admin -p --authenticationDatabase admin --eval "rs.status()"
    ```

---

## 2. Azure DevOps Agent (Self-Hosted) 🤖

O agente de CI/CD está configurado como um serviço nativo no host para máxima performance.
*   **Diretório:** `/opt/infra/ci-runner`
*   **Gestão via Systemd:** 
    - Iniciar: `sudo systemctl start vsts.agent.*`
    - Logs: `journalctl -u vsts.agent.* -f`

#### Configuração Manual
Se o token expirar ou o agente não subir:
1.  Acesse a pasta: `cd /opt/infra/ci-runner`
2.  Remova config antiga: `./config.sh remove`
3.  Configure novamente: `./config.sh`
4.  Instale/Inicie o serviço: `sudo ./svc.sh install && sudo ./svc.sh start`

---

## 3. Monitoramento e Logging 📊

*   **Grafana:** Central de dashboards personalizada.
*   **Prometheus:** Coleta métricas granulares do host e dos bancos.
*   **Loki:** Recebe logs via **Promtail**, mapeando logs do Docker para análise rápida.
*   **Alertmanager:** Envia alertas por e-mail com template HTML profissional ao detectar instabilidades.

---

## 4. Troubleshooting Manual 🛠️

### Redefinir Replicação MongoDB
Se houver divergência de IDs no Replica Set:
1. No Slave: `sudo rm -rf /opt/data/mongodb/*`
2. No Master: `rs.reconfig(...)` ou re-inicialize via `rs.initiate()`.

### Problemas de Permissão (Postgres)
Se o Postgres recusar o boot por erro de "directory not empty" ou permissão:
`sudo chown -R 999:999 /opt/data/postgres` e garanta que o diretório esteja limpo se estiver iniciando uma nova réplica.

---
**Equipe de Infraestrutura Company Infrastructure** 🛡️
