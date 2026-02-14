# Kubernetes Deployment for Todo Application

This directory contains all Kubernetes deployment resources for the Todo application, including Dockerfiles, Helm charts, and deployment scripts.

## Overview

The Todo application is deployed to Kubernetes using Helm for package management and release versioning. The deployment includes:

- **Frontend**: Next.js application with React 18+
- **Backend**: FastAPI application with Python 3.11+
- **Database**: PostgreSQL 16 with persistent storage
- **Ingress**: nginx-ingress for external access

## Directory Structure

```
k8s/
├── dockerfiles/           # Docker build definitions
│   ├── frontend.Dockerfile
│   └── backend.Dockerfile
├── helm/                  # Helm chart
│   └── todo-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       ├── templates/     # Kubernetes manifests
│       └── README.md
└── scripts/               # Deployment automation
    ├── build-images.sh
    ├── load-images.sh
    ├── deploy.sh
    ├── validate.sh
    ├── health-check.sh
    ├── monitor-resources.sh
    ├── rollback.sh
    └── cleanup.sh
```

## Prerequisites

Before deploying, ensure you have:

- **Kubernetes Cluster**: Local cluster running (minikube, kind, k3s, or Docker Desktop)
- **kubectl**: Configured and connected to your cluster
- **Helm**: Version 3+ installed
- **Docker**: For building container images
- **Ingress Controller**: Enabled in your cluster
- **Resources**: Minimum 4GB RAM, 4 CPU cores, 20GB disk space

### Verify Prerequisites

```bash
# Check Kubernetes cluster
kubectl cluster-info
kubectl get nodes

# Check Helm
helm version

# Check Docker
docker --version

# Check ingress controller
kubectl get pods -n ingress-nginx
```

## Quick Start

### 1. Build Container Images

```bash
./scripts/build-images.sh
```

This builds:
- `todo-frontend:latest` - Frontend Next.js application
- `todo-backend:latest` - Backend FastAPI application

### 2. Load Images to Cluster

```bash
./scripts/load-images.sh
```

Automatically detects your cluster type (minikube, kind, k3s, Docker Desktop) and loads images appropriately.

### 3. Deploy Application

```bash
./scripts/deploy.sh
```

This:
- Validates the Helm chart
- Installs or upgrades the release
- Waits for all pods to be ready
- Shows deployment status

### 4. Validate Deployment

```bash
./scripts/validate.sh
```

Checks:
- All pods are running
- Services have endpoints
- Health checks are passing
- Database is accepting connections

### 5. Configure Local DNS

Add to `/etc/hosts` (Windows: `C:\Windows\System32\drivers\etc\hosts`):

```
127.0.0.1 todo.local
```

### 6. Access Application

- **Frontend**: http://todo.local/
- **Backend API**: http://todo.local/api/health

## Deployment Scripts

### build-images.sh

Builds Docker images for frontend and backend using multi-stage builds.

```bash
./scripts/build-images.sh
```

### load-images.sh

Loads built images into the local Kubernetes cluster.

```bash
./scripts/load-images.sh
```

Supports: minikube, kind, k3s, Docker Desktop

### deploy.sh

Deploys the application using Helm.

```bash
./scripts/deploy.sh
```

Features:
- Automatic install or upgrade
- Chart validation with `helm lint`
- Waits for all resources to be ready
- 10-minute timeout

### validate.sh

Validates the deployment health.

```bash
./scripts/validate.sh
```

Checks:
- Namespace exists
- All pods running
- Services have endpoints
- Ingress configured
- PVC bound
- Health endpoints responding

### health-check.sh

Performs detailed health checks on all components.

```bash
./scripts/health-check.sh
```

Validates:
- Pod status (Running, Ready)
- Restart counts
- Health endpoints
- Service endpoints
- Ingress configuration

### monitor-resources.sh

Monitors resource usage for all components.

```bash
./scripts/monitor-resources.sh
```

Shows:
- Node resource usage
- Pod CPU and memory usage
- Resource requests and limits
- PVC usage
- Recent events

### rollback.sh

Rolls back to the previous Helm release.

```bash
./scripts/rollback.sh
```

Features:
- Shows release history
- Confirms before rollback
- Waits for rollback completion
- Verifies new pod status

### cleanup.sh

Removes all deployment resources.

```bash
./scripts/cleanup.sh
```

Removes:
- Helm release
- Namespace and all resources
- Optionally: cluster images
- Optionally: local Docker images

## Manual Deployment

If you prefer manual deployment:

### 1. Build Images

```bash
cd frontend
docker build -t todo-frontend:latest -f ../k8s/dockerfiles/frontend.Dockerfile .

cd ../backend
docker build -t todo-backend:latest -f ../k8s/dockerfiles/backend.Dockerfile .
```

### 2. Load Images (minikube example)

```bash
minikube image load todo-frontend:latest
minikube image load todo-backend:latest
```

### 3. Deploy with Helm

```bash
helm install todo-app ./helm/todo-app \
  --namespace todo-app \
  --create-namespace \
  --wait \
  --timeout 10m
```

### 4. Check Status

```bash
kubectl get all -n todo-app
helm status todo-app -n todo-app
```

## Configuration

### Custom Values

Create a custom values file:

```yaml
# custom-values.yaml
frontend:
  replicaCount: 2
  resources:
    limits:
      memory: "512Mi"

backend:
  config:
    logLevel: "DEBUG"

postgres:
  persistence:
    size: "2Gi"
```

Deploy with custom values:

```bash
helm install todo-app ./helm/todo-app \
  --namespace todo-app \
  --values custom-values.yaml
```

### Environment Variables

Configuration is managed through ConfigMaps and Secrets:

- **Frontend ConfigMap**: `NEXT_PUBLIC_API_URL`, `NODE_ENV`
- **Backend ConfigMap**: `LOG_LEVEL`, `CORS_ORIGINS`, database connection details
- **PostgreSQL Secret**: Database credentials
- **Backend Secret**: JWT secret, database URL

## Architecture

### Resource Dependencies

```
Namespace
  ├── ConfigMaps (frontend-config, backend-config)
  ├── Secrets (postgres-secret, backend-secret)
  ├── PersistentVolumeClaim (postgres-pvc)
  ├── PostgreSQL StatefulSet → postgres-service
  ├── Backend Deployment → backend-service
  ├── Frontend Deployment → frontend-service
  └── Ingress → frontend-service, backend-service
```

### Network Flow

```
User → Ingress (todo.local)
  ├── / → frontend-service:80 → frontend-deployment:3000
  └── /api → backend-service:80 → backend-deployment:8002
                                    └→ postgres-service:5432
```

## Troubleshooting

### Pods Not Starting

```bash
# Check pod status
kubectl get pods -n todo-app

# Describe pod
kubectl describe pod <pod-name> -n todo-app

# Check logs
kubectl logs <pod-name> -n todo-app

# Check events
kubectl get events -n todo-app --sort-by='.lastTimestamp'
```

### ImagePullBackOff

Images not loaded to cluster. Run:

```bash
./scripts/load-images.sh
```

### CrashLoopBackOff

Check application logs:

```bash
kubectl logs -n todo-app -l app=todo-backend --tail=50
```

### Database Connection Errors

```bash
# Check PostgreSQL pod
kubectl logs -n todo-app -l app=todo-postgres

# Check if database is ready
kubectl exec -n todo-app <postgres-pod> -- pg_isready -U postgres
```

### Ingress 404 Errors

```bash
# Check ingress configuration
kubectl describe ingress todo-ingress -n todo-app

# Check ingress controller logs
kubectl logs -n ingress-nginx -l app.kubernetes.io/component=controller
```

### PVC Not Binding

```bash
# Check PVC status
kubectl get pvc -n todo-app

# Check available storage classes
kubectl get storageclass

# Describe PVC for events
kubectl describe pvc postgres-pvc -n todo-app
```

## Maintenance

### Upgrade Application

```bash
# Rebuild images
./scripts/build-images.sh

# Load new images
./scripts/load-images.sh

# Upgrade release
helm upgrade todo-app ./helm/todo-app -n todo-app --wait
```

### Scale Components

```bash
# Scale frontend
kubectl scale deployment frontend-deployment -n todo-app --replicas=3

# Or update values.yaml and upgrade
helm upgrade todo-app ./helm/todo-app \
  --set frontend.replicaCount=3 \
  -n todo-app
```

### Backup Database

```bash
# Get PostgreSQL pod name
POSTGRES_POD=$(kubectl get pods -n todo-app -l app=todo-postgres -o jsonpath='{.items[0].metadata.name}')

# Dump database
kubectl exec -n todo-app $POSTGRES_POD -- \
  pg_dump -U postgres tododb > backup.sql
```

### Restore Database

```bash
# Copy backup to pod
kubectl cp backup.sql todo-app/$POSTGRES_POD:/tmp/backup.sql

# Restore
kubectl exec -n todo-app $POSTGRES_POD -- \
  psql -U postgres tododb < /tmp/backup.sql
```

## Security Considerations

- All containers run as non-root users (UID 1000 for frontend/backend, 999 for PostgreSQL)
- Secrets are base64 encoded and stored in Kubernetes secrets
- Resource limits prevent resource exhaustion attacks
- Network policies can be added for additional isolation
- Ingress can be configured with TLS for HTTPS

## Performance

### Resource Usage

Expected resource usage:
- **Frontend**: ~100-150Mi memory, ~50-100m CPU
- **Backend**: ~200-300Mi memory, ~100-200m CPU
- **PostgreSQL**: ~200-300Mi memory, ~100-200m CPU
- **Total**: ~500-750Mi memory, ~250-400m CPU

### Optimization

- Multi-stage Docker builds minimize image size
- Resource requests ensure guaranteed resources
- Resource limits prevent resource exhaustion
- Readiness probes prevent traffic to unhealthy pods
- Liveness probes restart unhealthy pods

## Development Workflow

1. Make code changes in `frontend/` or `backend/`
2. Rebuild images: `./scripts/build-images.sh`
3. Load images: `./scripts/load-images.sh`
4. Upgrade deployment: `helm upgrade todo-app ./helm/todo-app -n todo-app`
5. Verify: `./scripts/health-check.sh`

## CI/CD Integration

This deployment can be integrated into CI/CD pipelines:

```yaml
# Example GitHub Actions workflow
- name: Build images
  run: ./k8s/scripts/build-images.sh

- name: Load images
  run: ./k8s/scripts/load-images.sh

- name: Deploy
  run: ./k8s/scripts/deploy.sh

- name: Validate
  run: ./k8s/scripts/validate.sh
```

## Additional Resources

- [Helm Documentation](https://helm.sh/docs/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Docker Documentation](https://docs.docker.com/)
- [nginx-ingress Documentation](https://kubernetes.github.io/ingress-nginx/)

## Support

For detailed deployment instructions, see `helm/todo-app/README.md` and `../specs/004-local-k8s-deployment/quickstart.md`.
