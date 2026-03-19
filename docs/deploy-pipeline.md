# Guia Detalhado: Deploy via Pipeline (CI/CD)

Este documento detalha o fluxo de deploy automatizado utilizando a infraestrutura padronizada em `/opt/apps`.

---

## 0. Fluxo Visual de CI/CD (Multi-Branch) 🏗️

Abaixo está o fluxo automatizado de integração e entrega contínua:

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

## 1. Mapeamento de Portas e Rede
O seu container **não precisa** expor portas para o host (`ports: - "80:80"`). Ele deve apenas escutar internamente e estar na rede `web`.

No seu `docker-compose.yml`:
```yaml
services:
  meu-app:
    image: meu-registro.azurecr.io/imagem:tag
    networks:
      - web

networks:
  web:
    external: true
```

## 2. Configuração do Reverse Proxy (Nginx)
O arquivo deve ser criado em `/opt/infra/nginx/conf.d/meu-app.conf`:

```nginx
server {
    listen 80;
    server_name meu-app.example.com;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    http2 on;
    server_name meu-app.example.com;

    ssl_certificate     /etc/nginx/ssl/cloudflare.crt;
    ssl_certificate_key /etc/nginx/ssl/cloudflare.key;

    location / {
        proxy_pass http://meu-app:PORTA_INTERNA;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

## 3. Script de Atualização (Azure DevOps / GitHub Actions)
Como o agente de CI/CD está na VM, a pipeline só precisa rodar comandos locais.

**Passos da Pipeline:**
1. Gerar a imagem e subir para o Registry (Azure CR, Docker Hub, etc).
2. Conectar via SSH ou usar o Agente local para rodar:

```bash
# Navega para a pasta do app (onde está o docker-compose.yml)
cd /opt/apps/meu-app

# Roda o script de deploy padrão (ele faz o pull e o up -d)
sudo /opt/scripts/deploy.sh meu-app
```

## 4. Comandos Úteis para Debug na Pipeline
- Ver logs: `docker compose logs -f --tail=100`
- Ver status: `docker ps`
- Testar Nginx: `docker exec nginx-proxy nginx -t`

## 5. Variáveis de Ambiente (.env)
Evite colocar segredos no `docker-compose.yml`. Use um arquivo `.env` na pasta do app. Você pode fazer a pipeline sobrescrever esse arquivo antes do deploy.
