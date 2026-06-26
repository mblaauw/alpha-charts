# Security Policy

## Supported Versions

| Version | Supported          |
|---------|--------------------|
| 0.1.x   | :white_check_mark: |

## Reporting a Vulnerability

Report vulnerabilities to **security@example.com** — not the public issue tracker.

Vulnerabilities in upstream dependencies (e.g., Kubernetes, Helm, PostgreSQL, RustFS) should be reported to their respective maintainers.

## Charthouse Supply Chain

- Charts are packaged and signed via GitHub Actions using OCI-based signatures
- All container images referenced in charts are pinned to digest or semver tags
- Dependencies are scanned weekly via Trivy and Renovate
- Pull requests require passing lint, security scan, and conftest policy checks
