# Services Contract

**Resource Type**: Service
**API Version**: v1
**Purpose**: Provide stable network endpoints for application components

## Frontend Service

### Metadata

- **Name**: `frontend-service`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-frontend`
  - `component`: `frontend`
  - `managed-by`: `helm`

### Service Spec

**Type**: `ClusterIP` (internal only, exposed via Ingress)

**Selector**:
- `app`: `todo-frontend`

**Ports**:
- `port`: 80 (service port)
  - `targetPort`: 3000 (container port)
  - `protocol`: `TCP`
  - `name`: `http`

**SessionAffinity**: `None`

### Validation

**Pre-Deployment**:
- [ ] Deployment `frontend-deployment` exists
- [ ] Pods with label `app=todo-frontend` are running

**Post-Deployment**:
- [ ] Service created successfully
- [ ] Service has endpoints: `kubectl get endpoints frontend-service -n todo-app`
- [ ] DNS resolution works: `nslookup frontend-service.todo-app.svc.cluster.local`

**Connectivity Test**:
```bash
kubectl run -n todo-app test-pod --image=curlimages/curl --rm -it -- curl http://frontend-service
```

## Backend Service

### Metadata

- **Name**: `backend-service`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-backend`
  - `component`: `backend`
  - `managed-by`: `helm`

### Service Spec

**Type**: `ClusterIP` (internal only, exposed via Ingress)

**Selector**:
- `app`: `todo-backend`

**Ports**:
- `port`: 80 (service port)
  - `targetPort`: 8002 (container port)
  - `protocol`: `TCP`
  - `name`: `http`

**SessionAffinity**: `None`

### Validation

**Pre-Deployment**:
- [ ] Deployment `backend-deployment` exists
- [ ] Pods with label `app=todo-backend` are running

**Post-Deployment**:
- [ ] Service created successfully
- [ ] Service has endpoints: `kubectl get endpoints backend-service -n todo-app`
- [ ] DNS resolution works: `nslookup backend-service.todo-app.svc.cluster.local`

**Connectivity Test**:
```bash
kubectl run -n todo-app test-pod --image=curlimages/curl --rm -it -- curl http://backend-service/health
```

## PostgreSQL Service

### Metadata

- **Name**: `postgres-service`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-postgres`
  - `component`: `database`
  - `managed-by`: `helm`

### Service Spec

**Type**: `ClusterIP` (internal only, NOT exposed externally)

**Selector**:
- `app`: `todo-postgres`

**Ports**:
- `port`: 5432 (service port)
  - `targetPort`: 5432 (container port)
  - `protocol`: `TCP`
  - `name`: `postgres`

**SessionAffinity**: `None`

### Validation

**Pre-Deployment**:
- [ ] StatefulSet `postgres-statefulset` exists
- [ ] Pods with label `app=todo-postgres` are running

**Post-Deployment**:
- [ ] Service created successfully
- [ ] Service has endpoints: `kubectl get endpoints postgres-service -n todo-app`
- [ ] DNS resolution works: `nslookup postgres-service.todo-app.svc.cluster.local`

**Connectivity Test**:
```bash
kubectl run -n todo-app test-pod --image=postgres:16-alpine --rm -it -- psql -h postgres-service -U postgres -d tododb -c "SELECT 1"
```

## Service Discovery

All services are accessible via DNS within the cluster:

- **Frontend**: `frontend-service.todo-app.svc.cluster.local` or `frontend-service` (within namespace)
- **Backend**: `backend-service.todo-app.svc.cluster.local` or `backend-service` (within namespace)
- **PostgreSQL**: `postgres-service.todo-app.svc.cluster.local` or `postgres-service` (within namespace)

## Error Handling

**Service Has No Endpoints**:
- Cause: No pods match the selector
- Resolution: Verify deployment exists and pods are running with correct labels

**DNS Resolution Fails**:
- Cause: CoreDNS not working or service not created
- Resolution: Check CoreDNS pods, verify service exists

**Connection Refused**:
- Cause: Target port mismatch or pod not listening
- Resolution: Verify targetPort matches container port, check pod logs

**Timeout**:
- Cause: Network policy blocking traffic or pod not ready
- Resolution: Check network policies, verify pod readiness probes passing

## Agent Responsibilities

**Kubernetes Agent**:
- Generate service manifests from specification
- Validate with: `kubectl apply --dry-run=client -f services.yaml`
- Apply: `kubectl apply -f services.yaml -n todo-app`
- Verify endpoints exist after deployment
- Test connectivity between services

**Helm Agent**:
- Include services in Helm chart templates
- Parameterize service types and ports via values.yaml
- Install as part of release

**Cluster Intelligence Agent**:
- Monitor service endpoint health
- Detect selector mismatches
- Validate DNS resolution
- Report connectivity issues
