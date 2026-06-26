# alpha-quant

Helm chart for [Alpha-Quant](https://github.com/mblaauw/alpha-quant) — a deterministic strategy-policy and paper-trading engine.

## Prerequisites

- Kubernetes 1.25+
- An Alpha-Lake REST API endpoint (either deployed via the [alpha-lake](../alpha-lake/) chart or externally)

## Installing

```bash
helm repo add alpha-charts https://mblaauw.github.io/alpha-charts
helm install alpha-quant alpha-charts/alpha-quant \
  --set env.lakeBaseUrl=http://alpha-lake:8000 \
  --set secrets.lakeApiKey=your-api-key
```

## Configuration

### Environment

| Parameter | Default | Description |
|-----------|---------|-------------|
| `env.dataMode` | `live` | Data source mode (`live` or `fixture`) |
| `env.lakeMode` | `rest` | Alpha-Lake access mode (`rest` or `fixture`) |
| `env.lakeBaseUrl` | `http://alpha-lake:8000` | Alpha-Lake REST API base URL |
| `env.dashboardHost` | `0.0.0.0` | Dashboard bind address |
| `env.dashboardPort` | `8501` | Dashboard port |
| `env.refreshSeconds` | `60` | Dashboard auto-refresh interval |
| `env.stalenessHaltHours` | `30` | Hours before stale data triggers halt |
| `env.maxPositions` | `10` | Maximum concurrent positions |
| `env.initialCapital` | `100000` | Paper trading initial capital |
| `env.maxDrawdownPct` | `15.0` | Maximum drawdown before halt |
| `env.stopAtrMult` | `2.0` | ATR-based stop multiplier |

### Secrets

| Parameter | Description |
|-----------|-------------|
| `secrets.lakeApiKey` | API key for Alpha-Lake authenticated endpoints |

### Deployment

| Parameter | Default | Description |
|-----------|---------|-------------|
| `replicaCount` | `1` | Number of replicas |
| `image.repository` | `ghcr.io/mblaauw/alpha-quant` | Container image |
| `image.tag` | `latest` | Image tag |
| `image.pullPolicy` | `Always` | Image pull policy |

### Service

| Parameter | Default | Description |
|-----------|---------|-------------|
| `service.type` | `ClusterIP` | Service type |
| `service.port` | `8501` | Service port |

### Ingress

| Parameter | Default | Description |
|-----------|---------|-------------|
| `ingress.enabled` | `false` | Enable ingress |
| `ingress.className` | `""` | Ingress class name |
| `ingress.annotations` | `{}` | Ingress annotations |
| `ingress.hosts` | `[{"host": "quant.example.com", "paths": [{"/", "Prefix"}]}]` | Host rules |

### Persistence

| Parameter | Default | Description |
|-----------|---------|-------------|
| `persistence.enabled` | `true` | Enable PVC for `/app/data` |
| `persistence.size` | `10Gi` | PVC size |
| `persistence.storageClass` | `""` | Storage class |
| `persistence.accessMode` | `ReadWriteOnce` | Access mode |

### Autoscaling

| Parameter | Default | Description |
|-----------|---------|-------------|
| `autoscaling.enabled` | `false` | Enable HPA |
| `autoscaling.minReplicas` | `1` | Minimum replicas |
| `autoscaling.maxReplicas` | `5` | Maximum replicas |
| `autoscaling.targetCPUUtilizationPercentage` | `80` | CPU target |

### Probes

| Parameter | Default | Description |
|-----------|---------|-------------|
| `probes.liveness.enabled` | `true` | Liveness probe |
| `probes.liveness.path` | `/health` | Probe endpoint |
| `probes.readiness.enabled` | `true` | Readiness probe |
