# Kubernetes Resource Model

**Feature**: Local Kubernetes Deployment
**Date**: 2026-02-11
**Purpose**: Define all Kubernetes resources required for deploying the Todo application

## Resource Overview

This document defines the Kubernetes resource model for deploying the Todo application to a local cluster. All resources are deployed in the `todo-app` namespace and follow Phase IV constitutional principles.

## Namespace

**Resource**: Namespace
**Name**: `todo-app`
**Purpose**: Isolate application components from other workloads (FR-008)

**Attributes**:
- Name: `todo-app`
- Labels: `app=todo`, `environment=local`, `phase=iv`

## Deployments

### Frontend Deployment

**Resource**: Deployment
**Name**: `frontend-deployment`
**Purpose**: Manage frontend application pods

**Attributes**:
- Replicas: 1 (local deployment)
- Selector: `app=todo-frontend`
- Container Image: `todo-frontend:latest`
- Container Port: 3000
- Resource Requests: 128Mi memory, 100m CPU
- Resource Limits: 256Mi memory, 200m CPU
- Readiness Probe: HTTP GET / on port 3000, initialDelaySeconds=10, periodSeconds=5
- Liveness Probe: HTTP GET / on port 3000, initialDelaySeconds=15, periodSeconds=10
- Environment Variables: `NEXT_PUBLIC_API_URL` from ConfigMap
- Security Context: runAsNonRoot=true, runAsUser=1000

**Relationships**:
- Depends on: frontend-config ConfigMap
- Exposed by: frontend-service Service
- Accessed via: todo-ingress Ingress

### Backend Deployment

**Resource**: Deployment
**Name**: `backend-deployment`
**Purpose**: Manage backend API pods

**Attributes**:
- Replicas: 1 (local deployment)
- Selector: `app=todo-backend`
- Container Image: `todo-backend:latest`
- Container Port: 8002
- Resource Requests: 256Mi memory, 250m CPU
- Resource Limits: 512Mi memory, 500m CPU
- Readiness Probe: HTTP GET /health on port 8002, initialDelaySeconds=30, periodSeconds=5
- Liveness Probe: HTTP GET /health on port 8002, initialDelaySeconds=45, periodSeconds=10
- Environment Variables: `DATABASE_URL` from ConfigMap, `JWT_SECRET` from Secret
- Security Context: runAsNonRoot=true, runAsUser=1000

**Relationships**:
- Depends on: backend-config ConfigMap, backend-secret Secret, postgres-service Service
- Exposed by: backend-service Service
- Accessed via: todo-ingress Ingress

## StatefulSet

### PostgreSQL StatefulSet

**Resource**: StatefulSet
**Name**: `postgres-statefulset`
**Purpose**: Manage stateful database with persistent storage

**Attributes**:
- Replicas: 1 (single instance for local)
- Selector: `app=todo-postgres`
- Container Image: `postgres:16-alpine`
- Container Port: 5432
- Resource Requests: 256Mi memory, 250m CPU
- Resource Limits: 512Mi memory, 500m CPU
- Readiness Probe: exec `pg_isready -U postgres`, initialDelaySeconds=30, periodSeconds=5
- Liveness Probe: exec `pg_isready -U postgres`, initialDelaySeconds=45, periodSeconds=10
- Environment Variables: `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` from Secret
- Volume Mount: `/var/lib/postgresql/data` from PersistentVolumeClaim
- Security Context: runAsNonRoot=true, runAsUser=999 (postgres user)

**Relationships**:
- Depends on: postgres-secret Secret, postgres-pvc PersistentVolumeClaim
- Exposed by: postgres-service Service
- Accessed by: backend-deployment Deployment

## Services

### Frontend Service

**Resource**: Service
**Name**: `frontend-service`
**Type**: ClusterIP
**Purpose**: Provide stable network endpoint for frontend pods

**Attributes**:
- Selector: `app=todo-frontend`
- Port: 80 (external) → 3000 (container targetPort)
- Protocol: TCP

**Relationships**:
- Routes to: frontend-deployment pods
- Exposed via: todo-ingress Ingress

### Backend Service

**Resource**: Service
**Name**: `backend-service`
**Type**: ClusterIP
**Purpose**: Provide stable network endpoint for backend pods

**Attributes**:
- Selector: `app=todo-backend`
- Port: 80 (external) → 8002 (container targetPort)
- Protocol: TCP

**Relationships**:
- Routes to: backend-deployment pods
- Exposed via: todo-ingress Ingress
- Accessed by: frontend-deployment pods

### PostgreSQL Service

**Resource**: Service
**Name**: `postgres-service`
**Type**: ClusterIP
**Purpose**: Provide stable network endpoint for database

**Attributes**:
- Selector: `app=todo-postgres`
- Port: 5432 (external) → 5432 (container targetPort)
- Protocol: TCP

**Relationships**:
- Routes to: postgres-statefulset pods
- Accessed by: backend-deployment pods
- Not exposed externally (internal only)

## ConfigMaps

### Frontend ConfigMap

**Resource**: ConfigMap
**Name**: `frontend-config`
**Purpose**: Store non-sensitive frontend configuration

**Data**:
- `NEXT_PUBLIC_API_URL`: `http://todo.local/api` (Ingress endpoint)

**Relationships**:
- Consumed by: frontend-deployment

### Backend ConfigMap

**Resource**: ConfigMap
**Name**: `backend-config`
**Purpose**: Store non-sensitive backend configuration

**Data**:
- `DATABASE_URL`: `postgresql://postgres:PASSWORD@postgres-service:5432/tododb` (password from Secret)

**Relationships**:
- Consumed by: backend-deployment

## Secrets

### PostgreSQL Secret

**Resource**: Secret
**Name**: `postgres-secret`
**Type**: Opaque
**Purpose**: Store database credentials securely

**Data** (base64-encoded):
- `POSTGRES_USER`: `postgres`
- `POSTGRES_PASSWORD`: `<generated-secure-password>`
- `POSTGRES_DB`: `tododb`

**Relationships**:
- Consumed by: postgres-statefulset, backend-config

### Backend Secret

**Resource**: Secret
**Name**: `backend-secret`
**Type**: Opaque
**Purpose**: Store backend secrets securely

**Data** (base64-encoded):
- `JWT_SECRET`: `<generated-secure-secret>`

**Relationships**:
- Consumed by: backend-deployment

## PersistentVolumeClaim

### PostgreSQL PVC

**Resource**: PersistentVolumeClaim
**Name**: `postgres-pvc`
**Purpose**: Request persistent storage for database data

**Attributes**:
- Storage Class: `standard` (or cluster default)
- Access Mode: ReadWriteOnce
- Storage Size: 1Gi

**Relationships**:
- Consumed by: postgres-statefulset
- Backed by: Local storage (hostPath or local-path-provisioner)

## Ingress

### Todo Ingress

**Resource**: Ingress
**Name**: `todo-ingress`
**Purpose**: Route external HTTP traffic to frontend and backend services

**Attributes**:
- Ingress Class: `nginx` (or cluster default)
- Host: `todo.local`
- Rules:
  - Path `/` → frontend-service:80
  - Path `/api/` → backend-service:80

**Relationships**:
- Routes to: frontend-service, backend-service
- Requires: Ingress controller enabled in cluster
- Requires: `/etc/hosts` entry: `127.0.0.1 todo.local`

## Resource Dependencies

```
Namespace (todo-app)
  ↓
Secrets (postgres-secret, backend-secret)
  ↓
ConfigMaps (frontend-config, backend-config)
  ↓
PersistentVolumeClaim (postgres-pvc)
  ↓
StatefulSet (postgres-statefulset) → Service (postgres-service)
  ↓
Deployment (backend-deployment) → Service (backend-service)
  ↓
Deployment (frontend-deployment) → Service (frontend-service)
  ↓
Ingress (todo-ingress)
```

## Resource Labels

All resources include standard labels for organization and selection:

- `app`: Component identifier (`todo-frontend`, `todo-backend`, `todo-postgres`)
- `component`: Layer identifier (`frontend`, `backend`, `database`)
- `version`: Release version (e.g., `v1.0.0`)
- `managed-by`: `helm`
- `phase`: `iv`

## Resource Annotations

All resources include annotations for documentation:

- `description`: Human-readable purpose
- `spec-reference`: Link to spec.md
- `generated-by`: `agent` (indicates agent-generated)

## Validation Rules

All resources must satisfy:

1. **Namespace Isolation**: All resources in `todo-app` namespace
2. **Label Consistency**: All resources have required labels
3. **Security Context**: All containers run as non-root
4. **Resource Limits**: All containers have requests and limits defined
5. **Health Checks**: All deployments have readiness and liveness probes
6. **Configuration Externalization**: No hardcoded secrets or config in images
7. **Service Discovery**: All services use DNS names (e.g., `postgres-service`)
8. **Persistent Storage**: Database uses PVC, not emptyDir

## State Transitions

### Deployment Lifecycle

1. **Pending**: Resource created, waiting for scheduling
2. **ContainerCreating**: Pod scheduled, pulling image
3. **Running**: Container started, readiness probe pending
4. **Ready**: Readiness probe passing, accepting traffic
5. **Terminating**: Pod shutting down gracefully

### StatefulSet Lifecycle

1. **Pending**: Resource created, waiting for PVC binding
2. **PVCBound**: Storage allocated, pod scheduling
3. **ContainerCreating**: Pod scheduled, pulling image
4. **Running**: Container started, initialization in progress
5. **Ready**: Database initialized, accepting connections

## Error States

### Common Failure Modes

- **ImagePullBackOff**: Image not loaded to cluster → Run image load script
- **CrashLoopBackOff**: Container failing to start → Check logs, fix configuration
- **Pending (PVC)**: Storage not available → Check storage class, increase quota
- **Pending (Resources)**: Insufficient cluster resources → Reduce resource requests
- **Service Unreachable**: Selector mismatch → Verify pod labels match service selector
- **Ingress 404**: Ingress controller not enabled → Enable ingress addon

## Helm Integration

All resources are packaged in Helm chart `todo-app` with:

- **Chart.yaml**: Metadata (name, version, description)
- **values.yaml**: Configurable parameters (replicas, resources, image tags)
- **templates/**: Resource manifests with Go templating

Helm enables:
- Parameterized deployments
- Versioned releases
- Rollback capability
- Upgrade management
