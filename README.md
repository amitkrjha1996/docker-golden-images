# Docker Golden Images

[![Build, Scan and Publish](https://github.com/amitkrjha1996/docker-golden-images/actions/workflows/build-and-scan.yml/badge.svg?branch=main)](https://github.com/amitkrjha1996/docker-golden-images/actions/workflows/build-and-scan.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Reusable, security-conscious container base images for **.NET 10** and **Node.js 22**. This independent portfolio project demonstrates repeatable image builds, vulnerability scanning, GHCR publishing, SBOM/provenance generation, keyless signing, and sample-application smoke tests.

## Image catalogue

| Image | Dockerfile | Intended use |
|---|---|---|
| .NET 10 ASP.NET runtime | docker/dotnet/10/runtime.Dockerfile | Run ASP.NET Core applications |
| .NET 10 SDK | docker/dotnet/10/sdk.Dockerfile | Build and test .NET applications |
| Node.js 22 | docker/node/22/Dockerfile | Run Node.js applications |

The SDK image is a build-tool image. Use the ASP.NET runtime image for deployed .NET applications.

## Architecture

See the [CI/CD architecture diagram](docs/architecture.md) for the build, scan, publish, sign, verify, and smoke-test flow.

## Repository layout

    .github/
      dependabot.yml
      workflows/build-and-scan.yml
    docker/
      dotnet/10/runtime.Dockerfile
      dotnet/10/sdk.Dockerfile
      node/22/Dockerfile
    examples/
      dotnet/
      node/
    scripts/build-local.sh
    .dockerignore
    README.md
    LICENSE

## Prerequisites

- Docker Engine with BuildKit / Buildx
- Git
- Optional: Azure CLI and an Azure Container Registry (ACR) for a future ACR publishing extension

Check the local tools:

    docker --version
    docker buildx version
    git --version

## Build locally

Run these commands from the repository root:

    docker build -f docker/dotnet/10/runtime.Dockerfile -t golden-dotnet-aspnet:10 .
    docker build -f docker/dotnet/10/sdk.Dockerfile -t golden-dotnet-sdk:10 .
    docker build -f docker/node/22/Dockerfile -t golden-node:22 .

Or use the helper:

    chmod +x scripts/build-local.sh
    ./scripts/build-local.sh

Check the configured runtime users:

    docker image inspect golden-dotnet-aspnet:10 --format '{{.Config.User}}'
    docker image inspect golden-node:22 --format '{{.Config.User}}'

Runtime images are configured to run as non-root. The SDK image is intended for build stages and is not a production runtime image.

## Run sample applications

### Node.js sample

    docker build -f examples/node/Dockerfile -t golden-node-sample .
    docker run --rm -p 3000:3000 golden-node-sample

Open http://localhost:3000/health.

### .NET sample

    docker build -f examples/dotnet/Dockerfile -t golden-dotnet-sample .
    docker run --rm -p 8080:8080 golden-dotnet-sample

Open http://localhost:8080/health.

## CI, security scanning and publishing

The [Build, Scan and Publish workflow](.github/workflows/build-and-scan.yml):

1. Builds the .NET ASP.NET runtime, .NET SDK, and Node.js images.
2. Scans each built image with Trivy and fails on unresolved **CRITICAL** vulnerabilities.
3. On pushes to main and version tags (v*), publishes the scanned images to GHCR.
4. Generates SBOM and provenance attestations during publishing.
5. Signs each immutable image digest using keyless Sigstore Cosign.
6. Verifies the signature against the expected GitHub Actions identity and OIDC issuer.
7. Pulls the published digest and runs Node.js and .NET sample-app smoke tests.

Pull requests, manual runs, and the weekly scheduled run build and scan images. Publishing and registry smoke tests run only for push events covered by the workflow triggers. No Azure subscription, ACR, or personal access token is required for the GitHub-hosted workflow.

## Verification evidence

The [verified GitHub Actions run](https://github.com/amitkrjha1996/docker-golden-images/actions/runs/52227788824) completed successfully. The workflow builds and scans the three golden images, publishes on supported push events, signs image digests, and runs sample application smoke tests. Check the run details for the exact jobs and results.

## Pull published images

After a successful push to main, the workflow publishes these image names:

    docker pull ghcr.io/amitkrjha1996/docker-golden-images/dotnet-aspnet-10:latest
    docker pull ghcr.io/amitkrjha1996/docker-golden-images/dotnet-sdk-10:latest
    docker pull ghcr.io/amitkrjha1996/docker-golden-images/node-22:latest

For a versioned release, push an annotated tag:

    git checkout main
    git pull origin main
    git tag -a v1.0.0 -m "Release v1.0.0"
    git push origin v1.0.0

The workflow publishes version tags alongside the immutable SHA tag. A push to main updates latest.

**First-time package visibility:** GitHub may create GHCR packages as private. To allow unauthenticated public pulls, open each package under your GitHub profile, select **Package settings**, and change visibility to **Public**. Do not assume the package is public until you verify its settings.

## Verify image signatures

Install Cosign and verify an image using its published tag:

    cosign verify ghcr.io/amitkrjha1996/docker-golden-images/dotnet-aspnet-10:latest \
      --certificate-identity-regexp '^https://github.com/amitkrjha1996/docker-golden-images/.github/workflows/build-and-scan.yml@refs/heads/main$' \
      --certificate-oidc-issuer 'https://token.actions.githubusercontent.com'

Use the corresponding package name (dotnet-sdk-10 or node-22) to verify the other images. For a tag-triggered release, the signing identity contains the tag ref instead of refs/heads/main. Verification checks the signature, certificate identity, OIDC issuer, and image digest.

See the [Sigstore Cosign documentation](https://docs.sigstore.dev/) for installation and verification details.

## Optional Azure Container Registry publishing

The current workflow publishes to GHCR. ACR publishing is a future extension and requires an Azure subscription, an ACR instance, and a federated identity. When implementing it, use GitHub Actions OIDC rather than a long-lived client secret and grant only the minimum registry push permissions.

No Azure subscription is needed to clone, build, run, test, scan, or publish this project to GHCR.

## Security decisions and limitations

- Use official, versioned upstream image tags rather than floating latest base tags.
- Run application runtime images as non-root.
- Scan images before publishing.
- Publish SBOM and provenance attestations.
- Sign immutable image digests with keyless Cosign.
- Keep credentials out of Dockerfiles, build arguments, and committed files.
- A clean Trivy result is a point-in-time result, not a guarantee that an image has no vulnerabilities.
- Before production adoption, review upstream image digests and pin third-party GitHub Actions to reviewed immutable commit SHAs.

## Roadmap

- [x] Build .NET 10 runtime and SDK images and Node.js 22 image.
- [x] Scan built images with Trivy.
- [x] Publish images to GHCR on main and version-tag pushes.
- [x] Generate SBOM and provenance attestations.
- [x] Sign and verify published images with keyless Cosign.
- [x] Pull published image digests and smoke-test sample applications.
- [x] Run a weekly scheduled rebuild and vulnerability scan for upstream security updates.
- [ ] Add optional OIDC-based ACR publishing.
- [ ] Add multi-architecture builds (linux/amd64, linux/arm64).
- [ ] Publish versioned release notes and a compatibility matrix.

## Disclaimer

Independent learning and portfolio project. Not affiliated with Microsoft, Docker, or any employer. Verify upstream tags and security advisories before production use.

## License

MIT. See [LICENSE](LICENSE).
