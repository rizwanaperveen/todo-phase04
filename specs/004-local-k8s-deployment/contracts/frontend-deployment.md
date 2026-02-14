# Frontend Deployment Contract

**Resource Type**: Deployment
**API Version**: apps/v1
**Purpose**: Deploy and manage frontend application pods

## Specification Requirements

### Metadata

- **Name**: `frontend-deployment`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-frontend`
  - `component`: `frontend`
  - `version`: `{{ .Values.frontend.version }}`
  - `managed-by`: `helm`

### Deployment Spec

**Replicas**: 1 (local deployment, parameterized via Helm values)

**Selector**:
- `matchLabels`:
  - `app`: `todo-frontend`

**Strategy**:
- Type: `RollingUpdate`
- MaxSurge: 1
- MaxUnavailable: 0

### Pod Template

**Labels**:
- `app`: `todo-frontend`
- `component`: `frontend`
- `version`: `{{ .Values.frontend.version }}`

**Security Context** (Pod-level):
- `fsGroup`: 1000
- `runAsNonRoot`: true

### Container Spec

**Name**: `frontend`

**Image**: `todo-frontend:{{ .Values.frontend.imageTag }}`
- ImagePullPolicy: `IfNotPresent` (local images)

**Ports**:
- `containerPort`: 3000
  - `name`: `http`
  - `protocol`: `TCP`

**Environment Variables**:
- `NEXT_PUBLIC_API_URL`:
  - `valueFrom.configMapKeyRef`:
    - `name`: `frontend-config`
    - `key`: `NEXT_PUBLIC_API_URL`

**Resource Requirements**:
- `requests`:
  - `memory`: `128Mi`
  - `cpu`: `100m`
- `limits`:
  - `memory`: `256Mi`
  - `cpu`: `200m`

**Security Context** (Container-level):
- `runAsUser`: 1000
- `runAsNonRoot`: true
- `allowPrivilegeEscalation`: false
- `readOnlyRootFilesystem`: false (nginx needs write access to /tmp)
- `capabilities`:
  - `drop`: `["ALL"]`

**Readiness Probe**:
- `httpGet`:
  - `path`: `/`
  - `port`: 3000
  - `scheme`: `HTTP`
- `initialDelaySeconds`: 10
- `periodSeconds`: 5
- `timeoutSeconds`: 3
- `successThreshold`: 1
- `failureThreshold`: 3

**Liveness Probe**:
- `httpGet`:
  - `path`: `/`
  - `port`: 3000
  - `scheme`: `HTTP`
- `initialDelaySeconds`: 15
- `periodSeconds`: 10
- `timeoutSeconds`: 3
- `successThreshold`: 1
- `failureThreshold`: 3

## Dependencies

**Required Resources** (must exist before deployment):
- Namespace: `todo-app`
- ConfigMap: `frontend-config`

**Service Dependencies**:
- Backend service must be accessible at configured API URL

## Validation Criteria

**Pre-Deployment**:
- [ ] Container image `todo-frontend:latest` loaded to cluster
- [ ] ConfigMap `frontend-config` exists with `NEXT_PUBLIC_API_URL`
- [ ] Namespace `todo-app` exists

**Post-Deployment**:
- [ ] Deployment created successfully
- [ ] Pod reaches `Running` state within 2 minutes
- [ ] Readiness probe passes within 30 seconds of pod start
- [ ] Container logs show no errors
- [ ] HTTP GET to pod IP:3000 returns 200 OK

**Health Validation**:
- [ ] `kubectl get deployment frontend-deployment -n todo-app` shows 1/1 ready
- [ ] `kubectl get pods -n todo-app -l app=todo-frontend` shows Running status
- [ ] `kubectl logs -n todo-app -l app=todo-frontend` shows successful startup

## Error Handling

**ImagePullBackOff**:
- Cause: Image not loaded to cluster
- Resolution: Run `minikube image load todo-frontend:latest` or equivalent

**CrashLoopBackOff**:
- Cause: Container failing to start
- Resolution: Check logs with `kubectl logs -n todo-app -l app=todo-frontend`
- Common issues: Missing config, port conflict

**Readiness Probe Failing**:
- Cause: Application not responding on port 3000
- Resolution: Check if nginx is serving files, verify build output

**Resource Constraints**:
- Cause: Insufficient cluster resources
- Resolution: Reduce resource requests or increase cluster capacity

## Rollback Procedure

If deployment fails:
1. Check pod status: `kubectl get pods -n todo-app -l app=todo-frontend`
2. Check logs: `kubectl logs -n todo-app -l app=todo-frontend`
3. Rollback via Helm: `helm rollback todo-app -n todo-app`
4. Verify previous version is running

## Agent Responsibilities

**Docker Agent**:
- Generate Dockerfile for frontend (multi-stage: build + nginx runtime)
- Build image: `docker build -t todo-frontend:latest -f k8s/dockerfiles/frontend.Dockerfile frontend/`
- Load to cluster: `minikube image load todo-frontend:latest`

**Kubernetes Agent**:
- Generate this deployment manifest from specification
- Validate with: `kubectl apply --dry-run=client -f frontend-deployment.yaml`
- Apply: `kubectl apply -f frontend-deployment.yaml -n todo-app`
- Wait for ready: `kubectl rollout status deployment/frontend-deployment -n todo-app`

**Helm Agent**:
- Include this deployment in Helm chart templates
- Parameterize via values.yaml (replicas, resources, image tag)
- Install as part of release: `helm install todo-app ./k8s/helm/todo-app -n todo-app`
