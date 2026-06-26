# ADR 0002: OCI + GitHub Pages Helm Distribution

**Date:** 2026-06-26
**Status:** Accepted

## Context

End users need to discover and install these charts. Two distribution models are standard in the Helm ecosystem: classic `index.yaml` repositories (served over HTTP) and OCI-based registries.

## Decision

**Dual distribution.** Charts are published to both:

1. **GitHub Pages** — classic `index.yaml` repository at `https://mblaauw.github.io/alpha-charts` for `helm repo add`
2. **GHCR OCI** — OCI artifacts at `oci://ghcr.io/mblaauw/charts/alpha-lake` and `oci://ghcr.io/mblaauw/charts/alpha-quant` for `helm install`

## Rationale

- **GitHub Pages** provides backward compatibility with older Helm clients and tooling (`helm repo index`, Helmfile, ArgoCD classic repos)
- **OCI** is the modern Helm standard, integrates with OCI-compliant registries, and supports Cosign signing and SBOM attestation
- Both are free on GitHub

## Consequences

- Release workflow must package and push to both destinations
- Users have two installation paths — choose the one that fits their tooling
