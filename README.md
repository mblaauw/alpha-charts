# Alpha Charts

Helm charts for the Alpha ecosystem.

## Charts

| Chart | Description | Version |
|-------|-------------|---------|
| [alpha-lake](charts/alpha-lake/) | Stack-first, tri-temporal market-data lakehouse (FastAPI + Postgres + RustFS S3) | 0.1.0 |
| [alpha-quant](charts/alpha-quant/) | Deterministic strategy-policy and paper-trading engine dashboard | 0.1.0 |

## Usage

```bash
helm repo add alpha-charts https://mblaauw.github.io/alpha-charts
helm search repo alpha-charts
```

### Alpha-Lake

```bash
# Install with built-in Postgres and RustFS (default)
helm install alpha-lake alpha-charts/alpha-lake

# Install with external Postgres and S3
helm install alpha-lake alpha-charts/alpha-lake \
  --set postgres.enabled=false \
  --set rustfs.enabled=false \
  --set config.lake.catalog=postgresql://user:pass@external-host:5432/lake_catalog \
  --set config.s3.endpoint=external-s3:9000
```

### Alpha-Quant

```bash
# Requires an Alpha-Lake REST API endpoint
helm install alpha-quant alpha-charts/alpha-quant \
  --set env.lake.baseUrl=http://alpha-lake:8000 \
  --set secrets.lakeApiKey=your-api-key
```

## Repo Structure

```
charts/
├── alpha-lake/     # Lake chart — app + optional postgres + optional rustfs
└── alpha-quant/    # Quant chart — standalone trading engine dashboard
```

## Development

```bash
# Lint all charts
helm lint charts/*

# Render templates for review
helm template charts/alpha-lake
helm template charts/alpha-quant

# Package for release
helm package charts/alpha-lake -d docs/
helm package charts/alpha-quant -d docs/
helm repo index docs/
```

## License

Apache 2.0
