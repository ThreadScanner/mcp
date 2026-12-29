FROM node:22-slim

WORKDIR /app

COPY package.json index.mjs ./
RUN npm install --omit=dev --no-audit --no-fund && \
    chown -R node:node /app

USER node
ENV NODE_ENV=production

ENTRYPOINT ["node", "/app/index.mjs"]
