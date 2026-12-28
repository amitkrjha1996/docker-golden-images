# syntax=docker/dockerfile:1
FROM node:22-bookworm-slim

LABEL org.opencontainers.image.title="Golden Node.js 22" \
      org.opencontainers.image.description="Reusable Node.js 22 base image" \
      org.opencontainers.image.vendor="Amit Kumar Jha"

ENV NODE_ENV=production \
    NODE_OPTIONS=--enable-source-maps

RUN npm install --global npm@latest \
    && npm cache clean --force

WORKDIR /app
USER node
EXPOSE 3000
