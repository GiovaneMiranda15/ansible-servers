# Guia de Operações e Deploy 📖🚀

Este documento é o manual operacional para gerenciar a infraestrutura Company Infrastructure.

---

## 1. Acesso ao Servidor 🛡️
O acesso SSH segue padrões rígidos de segurança.
- **Porta**: `2222`
- **Usuário**: `deploy`
- **Método**: Chave SSH (Autenticação por senha desativada no host).

```bash
# Comando de acesso especializado
ssh -p 2222 deploy@<ip-do-servidor>
```

---

## 2. Redes Isoladas (Network Sandboxing) 🌐
A segurança baseia-se na separação total de tráfego:
- **`web-network`**: Tráfego público e balanceamento de carga.
- **`db-network`**: Rede de alta segurança para bancos de dados. **Aplicações devem estar em ambas as redes para funcionar.**
- **`monitor-network`**: Tráfego de telemetria e logs forenses.

---

## 3. Gestão de Bancos de Dados 🗄️
Localização física: `/opt/infra/databases`.

### Painéis de Administração:
- **pgAdmin**: `https://pgadmin.{{ server_domain }}`
- **phpMyAdmin**: `https://pma.{{ server_domain }}`
- **RedisInsight**: `https://redis.{{ server_domain }}`
- **Mongo Express**: `https://mongo.{{ server_domain }}`

---

## 4. Lifecycle de Novas Aplicações 🚀

Para subir um novo serviço siga o padrão Company:

1. **Preparação**: Crie o diretório em `/opt/apps/nome-do-app`.
2. **Docker Compose**: Certifique-se de herdar as redes externas:
   ```yaml
   networks:
     web-network:
       external: true
     db-network:
       external: true
   ```
3. **Nginx VHost**: Adicione o arquivo `.conf` em `/opt/infra/nginx/conf.d/`.
4. **Deploy**: No host, execute: `sudo /opt/scripts/deploy.sh nome-do-app`.

---

## 5. Manutenção e Recuperação (DR) 🔄
### Scripts de Utilidade (`/opt/scripts/`):
- `backup-postgres.sh`: Backup diário automatizado.
- `restore-postgres.sh`: Restauração rápida em caso de falha.
- `sync-data.sh`: Sincronização em tempo real para o nó de failover.

---

## 6. Saúde do Sistema 📈
- **Monitoramento**: Grafana Dashboards para CPU/RAM/Disco.
- **Logs Ativos**: Loki no Grafana para visualização em tempo real sem SSH.
- **Alertas**: Notificações críticas enviadas para `{{ alertmanager_email_to }}`.

---
**Status**: Operacional & Documentado 🚀🥂
**Company Infrastructure DevOps Team** 🛡️
