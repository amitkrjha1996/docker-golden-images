# syntax=docker/dockerfile:1
FROM ghcr.io/amitkrjha1996/docker-golden-images/dotnet-sdk-10:latest AS build
WORKDIR /src
COPY examples/dotnet/src/GoldenImages.Sample.csproj ./
RUN dotnet restore GoldenImages.Sample.csproj
COPY examples/dotnet/src/ ./
RUN dotnet publish GoldenImages.Sample.csproj -c Release -o /out --no-restore

FROM ghcr.io/amitkrjha1996/docker-golden-images/dotnet-aspnet-10:latest AS runtime
WORKDIR /app
ENV ASPNETCORE_HTTP_PORTS=8080
COPY --from=build --chown=$APP_UID:$APP_UID /out/ ./
USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "GoldenImages.Sample.dll"]
