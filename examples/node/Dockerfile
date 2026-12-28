# syntax=docker/dockerfile:1
FROM node:22-bookworm-slim AS dependencies
WORKDIR /app
COPY examples/node/package.json ./
RUN npm install --omit=dev

FROM node:22-bookworm-slim AS runtime
ENV NODE_ENV=production
WORKDIR /app
COPY --from=dependencies --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node examples/node/package.json ./package.json
COPY --chown=node:node examples/node/server.js ./server.js
USER node
EXPOSE 3000
CMD ["node", "server.js"]
