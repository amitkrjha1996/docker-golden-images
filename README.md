# Docker Golden Images

Reusable, security-conscious base images for **.NET 10** and **Node.js 22**.

> Independent portfolio project. Contains no employer-specific configuration, credentials, or private registry endpoints.

## Goals
- Standardize .NET and Node.js container foundations.
- Use versioned official upstream images, not floating `latest` tags.
- Run runtime workloads as non-root.
- Separate build tooling from production runtime.
- Build and scan images in GitHub Actions.
- Keep Azure Container Registry (ACR) publishing optional.

## Image matrix

| Image | Dockerfile | Upstream |
|---|---|---|
| .NET 10 ASP.NET runtime | `docker/dotnet/10/runtime.Dockerfile` | `mcr.microsoft.com/dotnet/aspnet:10.0` |
| .NET 10 SDK | `docker/dotnet/10/sdk.Dockerfile` | `mcr.microsoft.com/dotnet/sdk:10.0` |
| Node.js 22 | `docker/node/22/Dockerfile` | `node:22-bookworm-slim` |

The SDK image is for build/test stages. Use the ASP.NET runtime image for deployed ASP.NET Core applications.

## Structure
```text
.github/workflows/build-and-scan.yml
.github/dependabot.yml
docker/dotnet/10/{runtime,sdk}.Dockerfile
docker/node/22/Dockerfile
examples/dotnet/Dockerfile
examples/dotnet/src/{GoldenImages.Sample.csproj,Program.cs}
examples/node/{Dockerfile,package.json,server.js}
scripts/build-local.sh
.dockerignore
LICENSE
README.md
```

## Prerequisites
- Docker Engine with BuildKit / Buildx
- Git
- Optional: Azure CLI and an ACR instance

Check tools:
```bash
docker --version
docker buildx version
git --version
```

## Build locally
Run from the repository root:
```bash
docker build -f docker/dotnet/10/runtime.Dockerfile -t golden-dotnet-aspnet:10 .
docker build -f docker/dotnet/10/sdk.Dockerfile -t golden-dotnet-sdk:10 .
docker build -f docker/node/22/Dockerfile -t golden-node:22 .
```

Or:
```bash
chmod +x scripts/build-local.sh
./scripts/build-local.sh
```

Check runtime users:
```bash
docker image inspect golden-dotnet-aspnet:10 --format '{{.Config.User}}'
docker image inspect golden-node:22 --format '{{.Config.User}}'
```
Runtime images should not run as root. The SDK image is a build-tool image, not a production runtime.

## Run sample applications

### Node.js
```bash
docker build -f examples/node/Dockerfile -t golden-node-sample .
docker run --rm -p 3000:3000 golden-node-sample
```
Open http://localhost:3000/health.

### .NET 10
```bash
docker build -f examples/dotnet/Dockerfile -t golden-dotnet-sample .
docker run --rm -p 8080:8080 golden-dotnet-sample
```
Open http://localhost:8080/health.

## CI and scanning
The Build, Scan and Publish workflow builds each base image on pushes and pull requests, then scans it with Trivy. It fails on CRITICAL vulnerabilities. On pushes to `main` and version tags (`v*`), it publishes the images to GitHub Container Registry (GHCR) using the built-in `GITHUB_TOKEN`. Published images include BuildKit SBOM and provenance attestations (`sbom: true`, `provenance: mode=max`). No personal access token or Azure subscription is required. Review findings and rebuild after upstream updates. A clean scan is a point-in-time result, not a guarantee of zero vulnerabilities.

## Pull published images from GHCR

After the first successful publish, pull the images with:

```bash
docker pull ghcr.io/amitkrjha1996/docker-golden-images/dotnet-aspnet-10:latest
docker pull ghcr.io/amitkrjha1996/docker-golden-images/dotnet-sdk-10:latest
docker pull ghcr.io/amitkrjha1996/docker-golden-images/node-22:latest
```

Push a version tag such as `v1.0.0` to publish `1.0.0`, `1.0`, and `1` tags. Pushes to `main` update `latest`.

**First-time package visibility:** GitHub may create GHCR packages as private. After the first successful publish, open each package under your GitHub profile, select **Package settings**, and change visibility to **Public** if you want unauthenticated public pulls.

## Image signatures and verification

Images published to GHCR are signed by the publishing workflow with **Cosign keyless signing**. GitHub Actions OIDC obtains a short-lived signing identity from Sigstore; no long-lived private signing key or repository secret is stored. The workflow signs each immutable image digest after publishing and immediately verifies the signature against this repository's workflow identity.

Install Cosign, then verify an image (replace the tag with the one you want to verify):

```bash
cosign verify ghcr.io/amitkrjha1996/docker-golden-images/dotnet-aspnet-10:latest \
  --certificate-identity-regexp '^https://github.com/amitkrjha1996/docker-golden-images/.github/workflows/build-and-scan.yml@refs/heads/main
When an Azure subscription and ACR are available, configure GitHub repository secrets:
- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
- `ACR_NAME` (without `.azurecr.io`)

Use GitHub Actions OIDC federation rather than a long-lived client secret. Grant only the minimum registry push permissions. Publishing is intentionally not enabled by default.

No Azure subscription is needed to clone, build, run, or test this project locally or in GitHub Actions.

## Security decisions
- Start from official, versioned upstream images.
- Use non-root runtime identities.
- Exclude local secrets, caches, and build output through `.dockerignore`.
- Scan images before any optional publishing.
- Never put passwords, tokens, certificates, or private registry credentials in Dockerfiles, build arguments, or committed files.
- Before production adoption, pin third-party GitHub Actions to reviewed immutable commit SHAs and review upstream image digests.

## Roadmap
- [ ] Validate builds on a local Docker Engine.
- [ ] Add image size and build-time reports.
- [ ] Retain SBOM and provenance artifacts for releases.
- [x] Publish SBOM and provenance attestations with images.
- [x] Sign and verify published images with keyless Cosign.
- [ ] Add scheduled rebuilds for upstream security updates.
- [ ] Add optional OIDC-based ACR publishing.
- [ ] Add multi-architecture builds (`linux/amd64`, `linux/arm64`).
- [ ] Publish versioned release notes and compatibility matrix.

## Disclaimer
Independent learning and portfolio project. Not affiliated with Microsoft, Docker, or any employer. Verify upstream tags and security advisories before production use.

## License
MIT. See [LICENSE](LICENSE).
 \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

Use the corresponding package name (`dotnet-sdk-10` or `node-22`) to verify the other images. For version-tagged releases, adjust the certificate identity to the corresponding `refs/tags/v...` identity. Verification checks the signature, signing certificate identity, OIDC issuer, and image digest.

See the [Sigstore Cosign documentation](https://docs.sigstore.dev/) for installation and verification details.

## Optional ACR publishing
When an Azure subscription and ACR are available, configure GitHub repository secrets:
- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
- `ACR_NAME` (without `.azurecr.io`)

Use GitHub Actions OIDC federation rather than a long-lived client secret. Grant only the minimum registry push permissions. Publishing is intentionally not enabled by default.

No Azure subscription is needed to clone, build, run, or test this project locally or in GitHub Actions.

## Security decisions
- Start from official, versioned upstream images.
- Use non-root runtime identities.
- Exclude local secrets, caches, and build output through `.dockerignore`.
- Scan images before any optional publishing.
- Never put passwords, tokens, certificates, or private registry credentials in Dockerfiles, build arguments, or committed files.
- Before production adoption, pin third-party GitHub Actions to reviewed immutable commit SHAs and review upstream image digests.

## Roadmap
- [ ] Validate builds on a local Docker Engine.
- [ ] Add image size and build-time reports.
- [ ] Generate SBOMs and retain scan artifacts.
- [ ] Add image signing and provenance attestations.
- [ ] Add scheduled rebuilds for upstream security updates.
- [ ] Add optional OIDC-based ACR publishing.
- [ ] Add multi-architecture builds (`linux/amd64`, `linux/arm64`).
- [ ] Publish versioned release notes and compatibility matrix.

## Disclaimer
Independent learning and portfolio project. Not affiliated with Microsoft, Docker, or any employer. Verify upstream tags and security advisories before production use.

## License
MIT. See [LICENSE](LICENSE).

## Pull and verify published images

The publishing workflow now performs a registry pull of each image by immutable digest after Cosign verification. You can repeat the check from a clean machine with Docker and Cosign installed:

```bash
cosign verify ghcr.io/amitkrjha1996/docker-golden-images/dotnet-aspnet-10:latest \
  --certificate-identity-regexp '^https://github.com/amitkrjha1996/docker-golden-images/.github/workflows/build-and-scan.yml@refs/heads/main$' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com

docker pull ghcr.io/amitkrjha1996/docker-golden-images/dotnet-aspnet-10:latest
docker pull ghcr.io/amitkrjha1996/docker-golden-images/dotnet-sdk-10:latest
docker pull ghcr.io/amitkrjha1996/docker-golden-images/node-22:latest
```

To publish a versioned release after the main-branch checks pass, create and push an annotated Git tag:

```bash
git checkout main
git pull origin main
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

The tag push triggers the same build, scan, publish, SBOM, provenance, signing, verification, and registry-pull workflow. It publishes version tags alongside the immutable SHA tag.
