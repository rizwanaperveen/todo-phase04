# Backend Deployment Contract

**Resource Type**: Deployment
**API Version**: apps/v1
**Purpose**: Deploy and manage backend API pods

## Specification Requirements

### Metadata

- **Name**: `backend-deployment`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-backend`
  - `component`: `backend`
  - `version`: `{{ .Values.backend.version }}`
  - `managed-by`: `helm`

### Deployment Spec

**Replicas**: 1 (local deployment, parameterized via Helm values)

**Selector**:
- `matchLabels`:
  - `app`: `todo-backend`

**Strategy**:
- Type: `RollingUpdate`
- MaxSurge: 1
- MaxUnavailable: 0

### Pod Template

**Labels**:
- `app`: `todo-backend`
- `component`: `backend`
- `version`: `{{ .Values.backend.version }}`

**Security Context** (Pod-level):
- `fsGroup`: 1000
- `runAsNonRoot`: true

### Container Spec

**Name**: `backend`

**Image**: `todo-backend:{{ .Values.backend.imageTag }}`
- ImagePullPolicy: `IfNotPresent` (local images)

**Ports**:
- `containerPort`: 8002
  - `name`: `http`
  - `protocol`: `TCP`

**Environment Variables**:
- `DATABASE_URL`:
  - `value`: `postgresql://$(POSTGRES_USER):$(POSTGRES_PASSWORD)@postgres-service:5432/$(POSTGRES_DB)`
- `POSTGRES_USER`:
  - `valueFrom.secretKeyRef`:
    - `name`: `postgres-secret`
    - `key`: `POSTGRES_USER`
- `POSTGRES_PASSWORD`:
  - `valueFrom.secretKeyRef`:
    - `name`: `postgres-secret`
    - `key`: `POSTGRES_PASSWORD`
- `POSTGRES_DB`:
  - `valueFrom.secretKeyRef`:
    - `name`: `postgres-secret`
    - `key`: `POSTGRES_DB`
- `JWT_SECRET`:
  - `valueFrom.secretKeyRef`:
    - `name`: `backend-secret`
    - `key`: `JWT_SECRET`

**Resource Requirements**:
- `requests`:
  - `memory`: `256Mi`
  - `cpu`: `250m`
- `limits`:
  - `memory`: `512Mi`
  - `cpu`: `500m`

**Security Context** (Container-level):
- `runAsUser`: 1000
- `runAsNonRoot`: true
- `allowPrivilegeEscalation`: false
- `readOnlyRootFilesystem`: false (FastAPI needs write access for temp files)
- `capabilities`:
  - `drop`: `["ALL"]`

**Readiness Probe**:
- `httpGet`:
  - `path`: `/health`
  - `port`: 8002
  - `scheme`: `HTTP`
- `initialDelaySeconds`: 30
- `periodSeconds`: 5
- `timeoutSeconds`: 3
- `successThreshold`: 1
- `failureThreshold`: 3

**Liveness Probe**:
- `httpGet`:
  - `path`: `/health`
  - `port`: 8002
  - `scheme`: `HTTP`
- `initialDelaySeconds`: 45
- `periodSeconds`: 10
- `timeoutSeconds`: 3
- `successThreshold`: 1
- `failureThreshold`: 3

## Dependencies

**Required Resources** (must exist before deployment):
- Namespace: `todo-app`
- Secret: `postgres-secret` (database credentials)
- Secret: `backend-secret` (JWT secret)
- Service: `postgres-service` (database endpoint)

**Service Dependencies**:
- PostgreSQL database must be running and accepting connections

## Validation Criteria

**Pre-Deployment**:
- [ ] Container image `todo-backend:latest` loaded to cluster
- [ ] Secret `postgres-secret` exists with credentials
- [ ] Secret `backend-secret` exists with JWT_SECRET
- [ ] Service `postgres-service` exists and has endpoints
- [ ] Namespace `todo-app` exists

**Post-Deployment**:
- [ ] Deployment created successfully
- [ ] Pod reaches `Running` state within 2 minutes
- [ ] Readiness probe passes within 60 seconds of pod start
- [ ] Container logs show successful database connection
- [ ] HTTP GET to pod IP:8002/health returns 200 OK

**Health Validation**:
- [ ] `kubectl get deployment backend-deployment -n todo-app` shows 1/1 ready
- [ ] `kubectl get pods -n todo-app -l app=todo-backend` shows Running status
- [ ] `kubectl logs -n todo-app -l app=todo-backend` shows "Application startup complete"

## Error Handling

**ImagePullBackOff**:
- Cause: Image not loaded to cluster
- Resolution: Run `minikube image load todo-backend:latest` or equivalent

**CrashLoopBackOff**:
- Cause: Container failing to start
- Resolution: Check logs with `kubectl logs -n todo-app -l app=todo-backend`
- Common issues: Database connection failed, missing secrets, port conflict

**Readiness Probe Failing**:
- Cause: Application not responding on port 8002 or database unreachable
- Resolution: Verify database is running, check DATABASE_URL format, verify secrets

**Database Connection Errors**:
- Cause: PostgreSQL not ready or credentials incorrect
- Resolution: Check postgres-service endpoints, verify secret values, check database logs

**Resource Constraints**:
- Cause: Insufficient cluster resources
- Resolution: Reduce resource requests or increase cluster capacity

## Rollback Procedure

If deployment fails:
1. Check pod status: `kubectl get pods -n todo-app -l app=todo-backend`
2. Check logs: `kubectl logs -n todo-app -l app=todo-backend`
3. Check database connectivity: `kubectl exec -n todo-app -l app=todo-backend -- curl postgres-service:5432`
4. Rollback via Helm: `helm rollback todo-app -n todo-app`
5. Verify previous version is running

## Agent Responsibilities

**Docker Agent**:
- Generate Dockerfile for backend (multi-stage: dependencies + runtime)
- Build image: `docker build -t todo-backend:latest -f k8s/dockerfiles/backend.Dockerfile backend/`
- Load to cluster: `minikube image load todo-backend:latest`

**Kubernetes Agent**:
- Generate this deployment manifest from specification
- Validate with: `kubectl apply --dry-run=client -f backend-deployment.yaml`
- Apply: `kubectl apply -f backend-deployment.yaml -n todo-app`
- Wait for ready: `kubectl rollout status deployment/backend-deployment -n todo-app`
- Verify database connectivity before marking as complete

**Helm Agent**:
- Include this deployment in Helm chart templates
- Parameterize via values.yaml (replicas, resources, image tag, database URL)
- Install as part of release: `helm install todo-app ./k8s/helm/todo-app -n todo-app`
