# Docker Golden Images Architecture

```mermaid
flowchart TB
  SRC[Application source] --> CI[GitHub Actions]
  CI --> BUILD[Build .NET 10 runtime and SDK, Node.js 22]
  BUILD --> SCAN[Trivy scan]
  SCAN -->|Critical finding| FAIL[Fail pipeline]
  SCAN -->|Pass| PUBLISH[Publish to GHCR]
  PUBLISH --> SBOM[SBOM and provenance]
  PUBLISH --> SIGN[Keyless Cosign signing]
  SIGN --> VERIFY[Verify signature and digest]
  VERIFY --> TEST[Sample application smoke tests]
  TEST --> RELEASE[Verified image release]
  ACR[Optional future ACR] -. OIDC extension .-> CI
```

## Security gates

- Build and scan run for pull requests, pushes to main, and manual runs.
- Publishing runs for supported push events after the image scan job succeeds.
- Images are signed by digest using GitHub Actions OIDC and Sigstore Cosign.
- Published digests are pulled and sample applications are smoke-tested.
- ACR publishing is not currently implemented and requires a separately configured Azure environment.
