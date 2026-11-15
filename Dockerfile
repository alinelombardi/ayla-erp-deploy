# ─── Build do front (financeiro_front) ───────────────────────────────────────
FROM node:24-bookworm-slim AS front-build
WORKDIR /app/frontend
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
# Vazio = chama a API na mesma origem (front e back nesse mesmo container).
# Se um dia front e back forem hospedados separados, builda com
# --build-arg VITE_API_URL=https://erp-api.seudominio.com.br
ARG VITE_API_URL=""
ENV VITE_API_URL=$VITE_API_URL
RUN npm run build

# ─── Build do back (financeiro-back) ─────────────────────────────────────────
FROM node:24-bookworm-slim AS back-build
WORKDIR /app/backend
COPY backend/package*.json ./
RUN npm ci
COPY backend/ ./
RUN npx prisma generate

# ─── Imagem final ─────────────────────────────────────────────────────────────
# O back serve a API e, se existir backend/public/index.html, também serve o
# front buildado no mesmo endereço (ver src/server.js) — assim o ERP sobe como
# um serviço só, num único subdomínio.
FROM node:24-bookworm-slim
ENV NODE_ENV=production
WORKDIR /app
COPY --from=back-build --chown=node:node /app/backend ./
COPY --from=front-build --chown=node:node /app/frontend/dist ./public
USER node
EXPOSE 3000
CMD ["node", "src/server.js"]
