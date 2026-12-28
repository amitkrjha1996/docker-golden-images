# syntax=docker/dockerfile:1
FROM ghcr.io/amitkrjha1996/docker-golden-images/node-22:latest
ENV NODE_ENV=production
WORKDIR /app
COPY --chown=node:node examples/node/package.json ./package.json
COPY --chown=node:node examples/node/server.js ./server.js
USER node
EXPOSE 3000
CMD ["node", "server.js"]
