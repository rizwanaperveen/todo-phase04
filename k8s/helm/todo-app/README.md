# Todo Application Helm Chart

A Helm chart for deploying the Todo application (frontend, backend, and PostgreSQL database) to Kubernetes.

## Overview

This chart deploys a complete Todo application stack with:
- **Frontend**: Next.js application (React 18+)
- **Backend**: FastAPI application (Python 3.11+)
- **Database**: PostgreSQL 16 (with persistent storage)
- **Ingress**: nginx-ingress for external access

## Prerequisites

- Kubernetes 1.28+
- Helm 3+
- Local Kubernetes cluster (minikube, kind, k3s, or Docker Desktop)
- Ingress controller enabled
- Minimum 2GB RAM, 2 CPU cores available

## Installation

### Quick Start

```bash
# Install the chart
helm install todo-app . \
  --namespace todo-app \
  --create-namespace \
  --wait \
  --timeout 10m
```

### Custom Values

```bash
# Install with custom values
helm install todo-app . \
  --namespace todo-app \
  --create-namespace \
  --values custom-values.yaml
```

### Upgrade

```bash
# Upgrade existing release
helm upgrade todo-app . \
  --namespace todo-app \
  --wait \
  --timeout 10m
```

## Configuration

### Key Configuration Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `global.namespace` | Kubernetes namespace | `todo-app` |
| `global.environment` | Environment name | `local` |
| `frontend.replicaCount` | Number of frontend replicas | `1` |
| `frontend.image.repository` | Frontend image repository | `todo-frontend` |
| `frontend.image.tag` | Frontend image tag | `latest` |
| `frontend.resources.limits.memory` | Frontend memory limit | `256Mi` |
| `frontend.resources.limits.cpu` | Frontend CPU limit | `200m` |
| `backend.replicaCount` | Number of backend replicas | `1` |
| `backend.image.repository` | Backend image repository | `todo-backend` |
| `backend.image.tag` | Backend image tag | `latest` |
| `backend.resources.limits.memory` | Backend memory limit | `512Mi` |
| `backend.resources.limits.cpu` | Backend CPU limit | `500m` |
| `postgres.persistence.size` | PostgreSQL storage size | `1Gi` |
| `postgres.persistence.storageClass` | Storage class for PVC | `standard` |
| `ingress.enabled` | Enable ingress | `true` |
| `ingress.host` | Ingress hostname | `todo.local` |

### Full Configuration

See `values.yaml` for all available configuration options.

## Architecture

### Components

```
┌─────────────────────────────────────────────────────┐
│                   Ingress (nginx)                   │
│              Host: todo.local                       │
└─────────────┬───────────────────────┬───────────────┘
              │                       │
              │ /                     │ /api
              ▼                       ▼
    ┌─────────────────┐     ┌─────────────────┐
    │ Frontend Service│     │ Backend Service │
    │   (ClusterIP)   │     │   (ClusterIP)   │
    └────────┬────────┘     └────────┬────────┘
             │                       │
             ▼                       ▼
    ┌─────────────────┐     ┌─────────────────┐
    │    Frontend     │     │     Backend     │
    │   Deployment    │     │   Deployment    │
    │  (Next.js:3000) │     │ (FastAPI:8002)  │
    └─────────────────┘     └────────┬────────┘
                                     │
                                     ▼
                            ┌─────────────────┐
                            │ PostgreSQL      │
                            │  StatefulSet    │
                            │   (Port 5432)   │
                            └────────┬────────┘
                                     │
                                     ▼
                            ┌─────────────────┐
                            │      PVC        │
                            │   (1Gi storage) │
                            └─────────────────┘
```

### Resource Allocation

| Component | CPU Request | CPU Limit | Memory Request | Memory Limit |
|-----------|-------------|-----------|----------------|--------------|
| Frontend  | 100m        | 200m      | 128Mi          | 256Mi        |
| Backend   | 250m        | 500m      | 256Mi          | 512Mi        |
| PostgreSQL| 250m        | 500m      | 256Mi          | 512Mi        |
| **Total** | **600m**    | **1200m** | **640Mi**      | **1280Mi**   |

## Usage

### Access Application

1. Add to `/etc/hosts`:
   ```
   127.0.0.1 todo.local
   ```

2. Access frontend: http://todo.local/
3. Access backend API: http://todo.local/api/health

### Verify Deployment

```bash
# Check all resources
kubectl get all -n todo-app

# Check pod status
kubectl get pods -n todo-app

# Check logs
kubectl logs -n todo-app -l app=todo-backend
kubectl logs -n todo-app -l app=todo-frontend
kubectl logs -n todo-app -l app=todo-postgres
```

### Health Checks

All components have readiness and liveness probes:

- **Frontend**: HTTP GET / (readiness: 10s, liveness: 15s)
- **Backend**: HTTP GET /health (readiness: 30s, liveness: 45s)
- **PostgreSQL**: pg_isready (readiness: 30s, liveness: 45s)

## Management

### View Release Status

```bash
helm status todo-app -n todo-app
```

### View Release History

```bash
helm history todo-app -n todo-app
```

### Rollback

```bash
# Rollback to previous version
helm rollback todo-app -n todo-app

# Rollback to specific revision
helm rollback todo-app 1 -n todo-app
```

### Uninstall

```bash
helm uninstall todo-app -n todo-app
```

## Secrets Management

Secrets are automatically generated during installation using Helm template functions:

- **PostgreSQL Password**: 24-character random string
- **JWT Secret**: 32-character random string

Secrets are preserved across upgrades using the `lookup` function. To regenerate secrets, delete the secret resources before upgrading:

```bash
kubectl delete secret postgres-secret backend-secret -n todo-app
helm upgrade todo-app . -n todo-app
```

## Troubleshooting

### Pods Not Starting

```bash
# Check pod status
kubectl get pods -n todo-app

# Describe pod for events
kubectl describe pod <pod-name> -n todo-app

# Check logs
kubectl logs <pod-name> -n todo-app
```

### Database Connection Issues

```bash
# Check PostgreSQL pod
kubectl logs -n todo-app -l app=todo-postgres

# Test database connectivity
kubectl exec -n todo-app <backend-pod> -- \
  curl http://postgres-service:5432
```

### Ingress Not Working

```bash
# Check ingress status
kubectl get ingress -n todo-app
kubectl describe ingress todo-ingress -n todo-app

# Check ingress controller
kubectl get pods -n ingress-nginx
```

## Development

### Lint Chart

```bash
helm lint .
```

### Dry Run

```bash
helm install todo-app . \
  --namespace todo-app \
  --dry-run \
  --debug
```

### Template Rendering

```bash
helm template todo-app . \
  --namespace todo-app
```

## Security

- All containers run as non-root users
- Secrets are base64 encoded and stored in Kubernetes secrets
- Resource limits prevent resource exhaustion
- Security contexts enforce filesystem permissions

## License

See project LICENSE file.

## Support

For issues or questions, see the main project documentation.
