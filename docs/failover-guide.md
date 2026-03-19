# Failover & Recovery Guide (Master-Slave)

Este guia descreve como ativar o nó de redundância em caso de falha do servidor principal.

## 1. Replicação de Dados
Os dados estão sendo sincronizados via:
- **Arquivos**: `/opt/scripts/sync-data.sh` enviando para o IP secundário.
- **Bancos**: Replicação nativa ativada (Master Role).

## 2. Procedimento de Failover
Em caso de queda total:
1. **DNS/Cloudflare**: Aponte os registros A para o IP do servidor Secundário.
2. **Promover Bancos**:
   - **Postgres**: Execute `pg_ctl promote` no secundário.
   - **MariaDB**: Remova o `read_only = 1` se estiver em slave mode.
3. **Subir Aplicações**: Execute o `setup.sh` no novo servidor para garantir que os containers subam com os volumes sincronizados.

## 3. Recuperação (Failback)
Após o reparo do servidor principal:
1. Sincronize os dados do secundário de volta para o principal.
2. Inverta os papéis de Master/Slave temporariamente para não haver perda de dados.
3. Reposicione o DNS.
