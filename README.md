<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/mblaauw/alpha-quant/main/docs/assets/logo.png">
    <img src="https://raw.githubusercontent.com/mblaauw/alpha-quant/main/docs/assets/logo.png" width="180" alt="Alpha Charts">
  </picture>
</p>

<h1 align="center">Alpha Charts</h1>

<p align="center">
  <strong>Helm charts for the Alpha ecosystem — production-grade Kubernetes deployment</strong>
</p>

<p align="center">
  <a href="https://github.com/mblaauw/alpha-charts/actions/workflows/lint-test.yaml">
    <img src="https://github.com/mblaauw/alpha-charts/actions/workflows/lint-test.yaml/badge.svg" alt="Validate">
  </a>
  <a href="https://github.com/mblaauw/alpha-charts/actions/workflows/release.yaml">
    <img src="https://github.com/mblaauw/alpha-charts/actions/workflows/release.yaml/badge.svg" alt="Release">
  </a>
  <a href="https://github.com/mblaauw/alpha-charts/actions/workflows/security.yaml">
    <img src="https://github.com/mblaauw/alpha-charts/actions/workflows/security.yaml/badge.svg" alt="Security">
  </a>
  <a href="https://github.com/mblaauw/alpha-charts/blob/main/LICENSE">
    <img src="https://img.shields.io/badge/license-Apache%202.0-blue.svg" alt="License">
  </a>
  <a href="https://helm.sh">
    <img src="https://img.shields.io/badge/helm-v3.16+-blue?logo=helm" alt="Helm">
  </a>
  <a href="https://kubernetes.io">
    <img src="https://img.shields.io/badge/kubernetes-%3E%3D1.25-blue?logo=kubernetes" alt="Kubernetes">
  </a>
  <a href="https://mblaauw.github.io/alpha-charts">
    <img src="https://img.shields.io/badge/helm%20repo-alpha--charts-blue?logo=helm" alt="Helm Repo">
  </a>
</p>

---

## Charts

| Chart | Version | App Version | Description | Install |
|-------|---------|-------------|-------------|---------|
| [**alpha-lake**](charts/alpha-lake) | 0.1.0 | 0.1.0-alpha.1 | Tri-temporal market-data lakehouse with FastAPI, PostgreSQL & S3 | `helm install alpha-lake alpha-lake` |
| [**alpha-quant**](charts/alpha-quant) | 0.1.0 | 0.1.0-alpha.1 | Deterministic trading engine & paper-trading dashboard | `helm install alpha-quant alpha-quant` |

## Quick Start

### 1. Add the Helm repo

```bash
helm repo add alpha-charts https://mblaauw.github.io/alpha-charts
helm repo update
```

### 2. Deploy Alpha-Lake

```bash
# Full stack with built-in PostgreSQL and S3
helm install alpha-lake alpha-charts/alpha-lake

# With external dependencies
helm install alpha-lake alpha-charts/alpha-lake \
  --set postgres.enabled=false \
  --set rustfs.enabled=false \
  --set external.postgres.host=pg.example.com \
  --set external.s3.endpoint=s3.example.com:9000
```

> **Dashboard**: `kubectl port-forward svc/alpha-lake 8000:8000` → http://localhost:8000

### 3. Deploy Alpha-Quant

```bash
helm install alpha-quant alpha-charts/alpha-quant \
  --set env.lakeBaseUrl=http://alpha-lake:8000 \
  --set secrets.lakeApiKey=your-api-key

# Hot-reload configuration
helm upgrade alpha-quant alpha-charts/alpha-quant \
  --set env.maxPositions=15
```

> **Dashboard**: `kubectl port-forward svc/alpha-quant 8501:8501` → http://localhost:8501

### OCI Installation

```bash
helm install alpha-lake oci://ghcr.io/mblaauw/charts/alpha-lake --version 0.1.0
helm install alpha-quant oci://ghcr.io/mblaauw/charts/alpha-quant --version 0.1.0
```

## Architecture

```
                     ┌──────────────────────┐
                     │    External Market    │
                     │      Data APIs        │
                     └──────┬───────────────┘
                            ▼
┌─────────────────────────────────────────────────────┐
│                   Alpha-Lake                         │
│  ┌──────────┐  ┌──────────┐  ┌───────────────────┐  │
│  │ Postgres │  │  RustFS  │  │  FastAPI Server    │  │
│  │ Catalog  │  │  S3 Lake │  │  :8000             │  │
│  └──────────┘  └──────────┘  └────────┬──────────┘  │
└────────────────────────────────────────┼─────────────┘
                                         │ REST API
                                         ▼
┌─────────────────────────────────────────────────────┐
│                  Alpha-Quant                         │
│  ┌──────────────────────────────────────────────┐   │
│  │  Dashboard :8501                              │   │
│  │  Decision Engine · Paper Trading · Replay     │   │
│  └──────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────┘
```

## CI/CD Pipeline

```mermaid
flowchart LR
  PR[Pull Request] --> Lint[Lint & Template]
  PR --> Kubeconform[K8s Schema Validation<br/>v1.28–v1.31]
  PR --> Security[Trivy · Checkov<br/>SAST Scan]
  PR --> Pluto[Deprecated API Check]
  PR --> Tests[Helm Unit Tests]

  Merge((Merge to main)) --> Release[Release Workflow]
  Release --> OCI[Push to GHCR]
  Release --> Sign[Cosign Keyless Sign]
  Release --> SBOM[SPDX SBOM]
  Release --> Pages[GitHub Pages Index]
  Release --> Tag[GitHub Release]
```

## Repository Structure

```
alpha-charts/
├── charts/
│   ├── alpha-lake/          # Helm chart
│   │   ├── templates/       # Deployment, services, statefulsets, config, secrets, netpol, pdb
│   │   ├── tests/           # helm-unittest YAML tests
│   │   └── Chart.yaml
│   └── alpha-quant/         # Helm chart
│       ├── templates/
│       ├── tests/
│       └── Chart.yaml
├── .github/workflows/
│   ├── lint-test.yaml       # PR validation (lint, kubeconform, pluto, unittest)
│   ├── release.yaml         # Package → OCI → GH Pages → Release
│   └── security.yaml        # Trivy + Checkov scans
├── docs/adr/                # Architecture Decision Records
├── Makefile                 # Developer toolbelt
├── ct.yaml                  # chart-testing configuration
└── .pre-commit-config.yaml  # Git hooks
```

## Security

- **Trivy** — IaC vulnerability scanning on every PR
- **Checkov** — Kubernetes policy-as-code validation
- **Cosign** — Keyless artifact signing on release
- **SPDX SBOM** — Software Bill of Materials per release
- **Pluto** — Deprecated Kubernetes API detection
- **Dependabot** — Weekly dependency updates
- **Renovate** — Container image tag automation

## Development

```bash
# Prerequisites
make help

# Validate all charts
make validate

# Run unit tests
make test

# Security scan
make trivy

# Package for release
make package
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the full guide. In short:

1. Fork and branch from `main`
2. Use [Conventional Commits](https://www.conventionalcommits.org)
3. Ensure `make validate` passes
4. Open a PR with chart version bump if needed

## License

Apache 2.0 — see [LICENSE](LICENSE).

---

<p align="center">
  <sub>Built with ☕ and Helm · Part of the <a href="https://github.com/mblaauw">Alpha ecosystem</a></sub>
</p>
