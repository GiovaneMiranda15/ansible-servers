# Stage 1 - Build
FROM node:21-alpine AS build

WORKDIR /usr/src/app

# cache npm install by copying lock files first
COPY package*.json tsconfig.json ./
RUN npm ci

# copy prisma schema if used
COPY prisma ./prisma

# generate prisma client (if using)
RUN npx prisma generate || true

# copy sources and build
COPY . .
RUN npm run build

# Stage 2 - Production runtime
FROM node:21-alpine AS prod

ARG NODE_ENV=production
ENV NODE_ENV=${NODE_ENV}
ARG PORT=3000
ENV PORT=${PORT}

WORKDIR /usr/src/app

# Instala tzdata e utilitários mínimos
RUN apk add --no-cache tzdata curl wget

# Configura timezone
ENV TZ=America/Cuiaba
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo "$TZ" > /etc/timezone

# Copia apenas o necessário
COPY --from=build /usr/src/app/dist ./dist
COPY --from=build /usr/src/app/node_modules ./node_modules
COPY --from=build /usr/src/app/prisma ./prisma
COPY package*.json ./

# Executa como usuário não-root
USER node

EXPOSE ${PORT}

# Healthcheck
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
    CMD wget -qO- http://localhost:${PORT}/health || exit 1

CMD ["node", "dist/src/server.js"]
