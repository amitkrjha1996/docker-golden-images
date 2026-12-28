#!/usr/bin/env bash
set -euo pipefail

docker build -f docker/dotnet/10/runtime.Dockerfile -t golden-dotnet-aspnet:10 .
docker build -f docker/dotnet/10/sdk.Dockerfile -t golden-dotnet-sdk:10 .
docker build -f docker/node/22/Dockerfile -t golden-node:22 .

printf '\nBuilt images:\n'
docker image ls --format 'table {{.Repository}}\\t{{.Tag}}\\t{{.Size}}' | grep -E 'golden-(dotnet|node)' || true
