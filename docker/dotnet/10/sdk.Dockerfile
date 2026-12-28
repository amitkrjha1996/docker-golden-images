# syntax=docker/dockerfile:1
FROM mcr.microsoft.com/dotnet/sdk:10.0

LABEL org.opencontainers.image.title="Golden .NET 10 SDK" \
      org.opencontainers.image.description="Build and test image for .NET 10 applications" \
      org.opencontainers.image.vendor="Amit Kumar Jha"

WORKDIR /src
# Build/test tooling only. Do not use this image as a production runtime.
