# Infraestrutura Company Infrastructure (Ubuntu Server) 🚀🛡️

Este repositório contém a automação Ansible para provisionamento e gestão da nova infraestrutura de servidores da Company Infrastructure. O sistema foi desenhado para oferecer **Segurança Enterprise**, **Redes Segregadas** e **Alta Disponibilidade (HA)**.

---

## 🏛️ Visão Geral da Arquitetura

O servidor utiliza **Docker Swarm/Compose** com uma estratégia de isolamento de rede rigorosa:
- **`web-network`**: Tráfego externo controlado pelo Nginx Proxy.
- **`db-network`**: Rede privada e isolada para Bancos de Dados (sem acesso externo).
- **`monitor-network`**: Tráfego isolado para observabilidade (Grafana, Loki, Prometheus).

## 🛡️ Protocolos de Segurança
- **SSH Hardening**: Porta padrão alterada para **2222** com autenticação via chave.
- **Fail2Ban**: Monitoramento ativo de tentativas de intrusão.
- **Isolamento**: Containers rodam com limites de recursos e sem privilégios desnecessários.

---

## 🚀 Guia de Início Rápido

Para realizar o provisionamento completo de uma nova VM:

1.  **Configurar IP Estático**:
    ```bash
    sudo ./scripts/set-static-ip.sh 192.168.122.20
    ```
2.  **Executar Provisionamento**:
    ```bash
    ./scripts/setup.sh
    ```
3.  **Configurar Replicação (Opcional)**:
    ```bash
    ansible-playbook -i inventory/hosts.ini playbooks/setup_replication.yml
    ```

---

## 📂 Documentação Detalhada

Para facilitar a manutenção e o crescimento do projeto, a documentação foi dividida em guias especializados:

| Guia | Descrição |
| :--- | :--- |
| 🏗️ **[Detalhes Arquiteturais](docs/architectural_details.md)** | Funcionamento interno de bancos, replicação e agentes. |
| ✨ **[Guia de Instalação (Step-by-Step)](docs/setup_guide.md)** | Passo a passo desde a VM limpa até a replicação funcional. |
| 🚀 **[Guia de Operações & Deploy](docs/deployment_guide.md)** | Como subir novas aplicações e gerenciar o ciclo de vida. |
| 🔄 **[Estratégia de Failover](docs/failover-guide.md)** | Procedimentos para recuperação em caso de desastre. |
| 📈 **[Pipeline de CI/CD](docs/deploy-pipeline.md)** | Detalhes sobre a integração com Azure DevOps. |

---

## 🛠️ Stack de Tecnologia

### Core Infrastructure
- **Nginx Proxy Manager**: Gateway de tráfego com SSL Cloudflare Origin.
- **Portainer**: Interface visual para gestão de containers.
- **Watchtower**: Atualizações automáticas de segurança para containers.

### Databases & Persistence
- **Postgres 16 / MariaDB 10.11**: Bancos relacionais com réplica ativa.
- **Redis 7.2 / MongoDB 7.0**: Cache e NoSQL com alta performance.

### Observability
- **Grafana / Loki / Prometheus**: Monitoramento completo de logs e métricas.
- **Alertmanager**: Alertas proativos por e-mail (HTML Premium).

---
**Status**: Produção / HA-Ready 🚀🏆
**Equipe de Infraestrutura Company Infrastructure** 🛡️
