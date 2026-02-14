# PostgreSQL StatefulSet Contract

**Resource Type**: StatefulSet
**API Version**: apps/v1
**Purpose**: Deploy and manage stateful PostgreSQL database with persistent storage

## Specification Requirements

### Metadata

- **Name**: `postgres-statefulset`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-postgres`
  - `component`: `database`
  - `version`: `{{ .Values.postgres.version }}`
  - `managed-by`: `helm`

### StatefulSet Spec

**ServiceName**: `postgres-service` (headless service for stable network identity)

**Replicas**: 1 (single instance for local deployment)

**Selector**:
- `matchLabels`:
  - `app`: `todo-postgres`

**UpdateStrategy**:
- Type: `RollingUpdate`

### Pod Template

**Labels**:
- `app`: `todo-postgres`
- `component`: `database`
- `version`: `{{ .Values.postgres.version }}`

**Security Context** (Pod-level):
- `fsGroup`: 999 (postgres group)
- `runAsNonRoot`: true

### Container Spec

**Name**: `postgres`

**Image**: `postgres:16-alpine`
- ImagePullPolicy: `IfNotPresent`

**Ports**:
- `containerPort`: 5432
  - `name`: `postgres`
  - `protocol`: `TCP`

**Environment Variables**:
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
- `PGDATA`: `/var/lib/postgresql/data/pgdata` (subdirectory to avoid permission issues)

**Volume Mounts**:
- `name`: `postgres-storage`
  - `mountPath`: `/var/lib/postgresql/data`

**Resource Requirements**:
- `requests`:
  - `memory`: `256Mi`
  - `cpu`: `250m`
- `limits`:
  - `memory`: `512Mi`
  - `cpu`: `500m`

**Security Context** (Container-level):
- `runAsUser`: 999 (postgres user)
- `runAsNonRoot`: true
- `allowPrivilegeEscalation`: false
- `readOnlyRootFilesystem`: false (postgres needs write access)
- `capabilities`:
  - `drop`: `["ALL"]`

**Readiness Probe**:
- `exec`:
  - `command`: `["pg_isready", "-U", "postgres"]`
- `initialDelaySeconds`: 30
- `periodSeconds`: 5
- `timeoutSeconds`: 3
- `successThreshold`: 1
- `failureThreshold`: 3

**Liveness Probe**:
- `exec`:
  - `command`: `["pg_isready", "-U", "postgres"]`
- `initialDelaySeconds`: 45
- `periodSeconds`: 10
- `timeoutSeconds`: 3
- `successThreshold`: 1
- `failureThreshold`: 3

### Volume Claim Templates

**Name**: `postgres-storage`

**Spec**:
- `accessModes`: `["ReadWriteOnce"]`
- `storageClassName`: `standard` (or cluster default)
- `resources`:
  - `requests`:
    - `storage`: `1Gi`

## Dependencies

**Required Resources** (must exist before deployment):
- Namespace: `todo-app`
- Secret: `postgres-secret` (database credentials)
- StorageClass: `standard` (or cluster default)

**Service Dependencies**:
- None (database is the foundational service)

## Validation Criteria

**Pre-Deployment**:
- [ ] Secret `postgres-secret` exists with credentials
- [ ] StorageClass available for PVC binding
- [ ] Namespace `todo-app` exists
- [ ] Sufficient cluster storage available (1Gi)

**Post-Deployment**:
- [ ] StatefulSet created successfully
- [ ] PVC `postgres-storage-postgres-statefulset-0` created and bound
- [ ] Pod reaches `Running` state within 3 minutes
- [ ] Readiness probe passes within 60 seconds of pod start
- [ ] Container logs show "database system is ready to accept connections"

**Health Validation**:
- [ ] `kubectl get statefulset postgres-statefulset -n todo-app` shows 1/1 ready
- [ ] `kubectl get pods -n todo-app -l app=todo-postgres` shows Running status
- [ ] `kubectl get pvc -n todo-app` shows postgres-storage PVC as Bound
- [ ] `kubectl logs -n todo-app -l app=todo-postgres` shows successful initialization

**Data Persistence Validation**:
- [ ] Create test data in database
- [ ] Delete pod: `kubectl delete pod -n todo-app -l app=todo-postgres`
- [ ] Wait for pod to restart
- [ ] Verify test data still exists

## Error Handling

**Pending (PVC)**:
- Cause: PVC not binding to storage
- Resolution: Check storage class exists, verify cluster has available storage

**CrashLoopBackOff**:
- Cause: Container failing to start
- Resolution: Check logs with `kubectl logs -n todo-app -l app=todo-postgres`
- Common issues: Permission errors on data directory, invalid credentials, corrupted data

**Readiness Probe Failing**:
- Cause: Database not accepting connections
- Resolution: Check logs for initialization errors, verify PGDATA path, check permissions

**Data Directory Permission Errors**:
- Cause: fsGroup or runAsUser mismatch
- Resolution: Verify security context settings, check PVC permissions

**Initialization Errors**:
- Cause: Invalid POSTGRES_USER, POSTGRES_PASSWORD, or POSTGRES_DB
- Resolution: Verify secret values are correct and base64-encoded

## Rollback Procedure

If deployment fails:
1. Check pod status: `kubectl get pods -n todo-app -l app=todo-postgres`
2. Check logs: `kubectl logs -n todo-app -l app=todo-postgres`
3. Check PVC status: `kubectl get pvc -n todo-app`
4. If data corruption suspected, delete PVC and redeploy (data loss)
5. Rollback via Helm: `helm rollback todo-app -n todo-app`

## Data Backup and Recovery

**Backup** (manual for Phase IV):
```bash
kubectl exec -n todo-app postgres-statefulset-0 -- pg_dump -U postgres tododb > backup.sql
```

**Restore** (manual for Phase IV):
```bash
kubectl exec -i -n todo-app postgres-statefulset-0 -- psql -U postgres tododb < backup.sql
```

## Agent Responsibilities

**Kubernetes Agent**:
- Generate this StatefulSet manifest from specification
- Validate with: `kubectl apply --dry-run=client -f postgres-statefulset.yaml`
- Apply: `kubectl apply -f postgres-statefulset.yaml -n todo-app`
- Wait for ready: `kubectl rollout status statefulset/postgres-statefulset -n todo-app`
- Verify PVC is bound before proceeding
- Verify database accepts connections before deploying backend

**Helm Agent**:
- Include this StatefulSet in Helm chart templates
- Parameterize via values.yaml (replicas, resources, storage size)
- Install as part of release: `helm install todo-app ./k8s/helm/todo-app -n todo-app`

**Cluster Intelligence Agent**:
- Monitor PVC binding status
- Check for storage capacity issues
- Validate data persistence across pod restarts
- Report any data directory permission errors
