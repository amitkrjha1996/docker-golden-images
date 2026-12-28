# syntax=docker/dockerfile:1
FROM mcr.microsoft.com/dotnet/aspnet:10.0

LABEL org.opencontainers.image.title="Golden .NET 10 ASP.NET Runtime" \
      org.opencontainers.image.description="Reusable non-root ASP.NET Core runtime base image" \
      org.opencontainers.image.vendor="Amit Kumar Jha"

ENV ASPNETCORE_HTTP_PORTS=8080 \
    DOTNET_EnableDiagnostics=0

WORKDIR /app
USER $APP_UID
EXPOSE 8080
