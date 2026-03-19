# Topologia de Infraestrutura e CI/CD 🌐📐

Este documento fornece uma visão visual de como toda a infraestrutura da Company Infrastructure está estruturada, desde o desenvolvimento até a alta disponibilidade em produção.

---

## 1. Visão Geral da Infraestrutura (3 VMs)

A infraestrutura é composta por três máquinas virtuais (VMs) na Azure, divididas por ambientes:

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

## 2. Arquitetura Interna das VMs (Containers & Redes)

Cada VM possui uma estrutura de rede isolada para segurança e organização dos containers.

```mermaid
graph LR
    subgraph "Host VM"
        direction TB
        NGINX[Nginx Reverse Proxy]
        
        subgraph "Rede: web-network (Exposta)"
            APP[App Container]
            UIs[PgAdmin / RedisInsight]
        end

        subgraph "Rede: db-network (Isolada)"
            DB_Postgres[(PostgreSQL)]
            DB_Redis[(Redis)]
            DB_Mongo[(MongoDB)]
        end

        NGINX --> APP
        NGINX --> UIs
        APP --> DB_Postgres
        APP --> DB_Redis
        APP --> DB_Mongo
    end
```

---

## 3. Topologia de Replicação de Dados

Os bancos de dados em produção rodam com replicação ativa entre `primary` e `replica`.

```mermaid
graph TD
    subgraph "VM Primary (Master)"
        PG_M[(Postgres Master)]
        MG_M[(Mongo Primary)]
        RD_M[(Redis Master)]
    end

    subgraph "VM Replica (Standby)"
        PG_S[(Postgres Standby)]
        MG_S[(Mongo Secondary)]
        RD_S[(Redis Replica)]
    end

    PG_M -- "Streaming Replication" --> PG_S
    MG_M -- "Replica Set (rs0)" --> MG_S
    RD_M -- "Master-Replica" --> RD_S

    style PG_M fill:#eef,stroke:#333
    style PG_S fill:#eef,stroke:#333
    style MG_M fill:#efe,stroke:#333
    style MG_S fill:#efe,stroke:#333
```

---

## 4. Fluxo de CI/CD (Multi-Branch)

O ciclo de vida do código segue um fluxo automatizado baseado em branches no Azure DevOps.

```mermaid
sequenceDiagram
    participant Dev as Desenvolvedor
    participant Git as Git (Branches)
    participant Pipe as Azure Pipelines
    participant Registry as Azure Container Registry
    participant VM as Servidores (VMs)

    Dev->>Git: Push para branch específica
    
    rect rgb(200, 230, 255)
        Note over Git, VM: Branch: development
        Git->>Pipe: Trigger
        Pipe->>Pipe: Build & Test (Linter/Unit)
    end

    rect rgb(200, 255, 200)
        Note over Git, VM: Branch: staging
        Git->>Pipe: Trigger
        Pipe->>Registry: Build & Push IMAGE:staging
        Pipe->>VM: Deploy na VM Standalone
    end

    rect rgb(255, 230, 200)
        Note over Git, VM: Branch: main (Production)
        Git->>Pipe: Trigger
        Pipe->>Registry: Build & Push IMAGE:latest
        Pipe->>VM: Deploy na VM Primary & Replica
    end
```

---
**Equipe de Infraestrutura Company Infrastructure** 🛡️
