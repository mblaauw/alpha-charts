# alpha-lake

Helm chart for [Alpha-Lake](https://github.com/mblaauw/alpha-lake) — a stack-first, tri-temporal market-data lakehouse.

## Prerequisites

- Kubernetes 1.25+
- Helm 3.8+

## Installing

```bash
helm repo add alpha-charts https://mblaauw.github.io/alpha-charts

# Install with built-in Postgres and RustFS (default)
helm install alpha-lake alpha-charts/alpha-lake

# Install with external Postgres and S3
helm install alpha-lake alpha-charts/alpha-lake \
  --set postgres.enabled=false \
  --set rustfs.enabled=false \
  --set external.postgres.host=my-postgres.example.com \
  --set external.s3.endpoint=my-s3.example.com:9000
```

## Components

| Component | Default | Template | Description |
|-----------|---------|----------|-------------|
| **app** | enabled | `deployment.yaml` | FastAPI server (port 8000) |
| **postgres** | enabled | `postgres/statefulset.yaml` | PostgreSQL 17 catalog |
| **rustfs** | enabled | `rustfs/statefulset.yaml` | S3-compatible object storage |

## Configuration

### App

| Parameter | Default | Description |
|-----------|---------|-------------|
| `app.image.repository` | `ghcr.io/mblaauw/alpha-lake` | Container image |
| `app.image.tag` | `latest` | Image tag |
| `app.replicaCount` | `1` | Replicas |
| `app.service.port` | `8000` | Service port |
| `app.resources` | `{}` | Resource limits |

### Postgres

| Parameter | Default | Description |
|-----------|---------|-------------|
| `postgres.enabled` | `true` | Deploy built-in PostgreSQL |
| `postgres.image.tag` | `17-alpine` | Postgres version |
| `postgres.database` | `lake_catalog` | Database name |
| `postgres.user` | `lake` | Database user |
| `postgres.password` | `lake` | Database password |
| `postgres.persistence.size` | `50Gi` | PVC size |

### RustFS S3

| Parameter | Default | Description |
|-----------|---------|-------------|
| `rustfs.enabled` | `true` | Deploy built-in RustFS |
| `rustfs.ports.s3` | `9000` | S3 API port |
| `rustfs.ports.console` | `9001` | Console port |
| `rustfs.accessKey` | `rustfsadmin` | S3 access key |
| `rustfs.secretKey` | `rustfsadmin` | S3 secret key |
| `rustfs.persistence.size` | `100Gi` | PVC size |

### External endpoints (used when postgres/rustfs is disabled)

| Parameter | Description |
|-----------|-------------|
| `external.postgres.host` | External PostgreSQL hostname |
| `external.postgres.port` | External PostgreSQL port |
| `external.postgres.database` | External PostgreSQL database |
| `external.postgres.user` | External PostgreSQL user |
| `external.postgres.password` | External PostgreSQL password |
| `external.s3.endpoint` | External S3 endpoint (host:port) |
| `external.s3.accessKey` | External S3 access key |
| `external.s3.secretKey` | External S3 secret key |

### Secrets (API keys)

All secrets are empty by default. Set them for data ingestion:

| Secret key | Source |
|-----------|--------|
| `secrets.eodhdApiKey` | EODHD |
| `secrets.tiingoApiKey` | Tiingo |
| `secrets.alpacaApiKeyId` | Alpaca |
| `secrets.alpacaApiSecretKey` | Alpaca |
| `secrets.alphavApiKey` | Alpha Vantage |
| `secrets.openfigiApiKey` | OpenFIGI |
| `secrets.redditApiKey` | Reddit |
| `secrets.quiverApiKey` | Quiver Quantitative |
| `secrets.marketauxApiKey` | Marketaux |
| `secrets.finnhubApiKey` | Finnhub |
| `secrets.fmpApiKey` | Financial Modeling Prep |

### Ingress

| Parameter | Default | Description |
|-----------|---------|-------------|
| `ingress.enabled` | `false` | Enable ingress |
| `ingress.className` | `""` | Ingress class name |
| `ingress.hosts` | `[{"host": "lake.example.com", ...}]` | Host rules |

### Quality thresholds

| Parameter | Default | Description |
|-----------|---------|-------------|
| `quality.barsMaxStalenessDays` | `2` | Max days for bar staleness |
| `quality.haltOnStalePrices` | `true` | Halt on stale prices |
| `quality.earningsCalendarMaxStalenessDays` | `7` | Earnings calendar staleness |
| `quality.fundamentalsMaxStalenessDays` | `30` | Fundamentals staleness |
| `quality.insiderTxMaxStalenessDays` | `3` | Insider transactions staleness |
