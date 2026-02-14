# Quickstart: Local Kubernetes Deployment

**Feature**: Todo Application Phase IV Deployment
**Target**: Local Kubernetes cluster (Minikube, kind, k3s, or Docker Desktop)
**Deployment Method**: Agent-driven, Helm-based

## Prerequisites

Before starting, ensure you have:

- [ ] Local Kubernetes cluster installed and running
- [ ] Docker installed and running
- [ ] kubectl CLI installed and configured
- [ ] Helm 3+ installed
- [ ] Ingress controller enabled in cluster
- [ ] Minimum 4GB RAM, 4 CPU cores, 20GB disk space available
- [ ] Application source code (frontend/, backend/) available

### Verify Prerequisites

```bash
# Check Kubernetes cluster
kubectl cluster-info
kubectl get nodes

# Check Docker
docker --version
docker ps

# Check kubectl
kubectl version --client

# Check Helm
helm version

# Check ingress controller (example for minikube)
kubectl get pods -n ingress-nginx
```

## Deployment Overview

The deployment process follows this sequence:

1. **Prerequisites Validation** - Verify cluster and tools
2. **Image Building** - Build frontend and backend Docker images
3. **Image Loading** - Load images into cluster registry
4. **Helm Chart Generation** - Agents create Kubernetes manifests
5. **Helm Install** - Deploy application to cluster
6. **Health Validation** - Verify all components are healthy
7. **Ingress Configuration** - Configure local DNS
8. **Application Testing** - Verify functionality

**Estimated Time**: 10 minutes

## Step 1: Prerequisites Validation

### Enable Ingress Controller

**Minikube**:
```bash
minikube addons enable ingress
```

**kind**:
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
```

**k3s**:
Traefik ingress controller is enabled by default.

**Docker Desktop Kubernetes**:
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/cloud/deploy.yaml
```

### Verify Ingress Controller

```bash
kubectl get pods -n ingress-nginx
# Wait for all pods to be Running
```

## Step 2: Build Container Images

### Frontend Image

```bash
cd frontend
docker build -t todo-frontend:latest -f ../k8s/dockerfiles/frontend.Dockerfile .
cd ..
```

**Expected Output**: Image built successfully, tagged as `todo-frontend:latest`

### Backend Image

```bash
cd backend
docker build -t todo-backend:latest -f ../k8s/dockerfiles/backend.Dockerfile .
cd ..
```

**Expected Output**: Image built successfully, tagged as `todo-backend:latest`

### Verify Images

```bash
docker images | grep todo
# Should show:
# todo-frontend   latest   <image-id>   <time>   <size>
# todo-backend    latest   <image-id>   <time>   <size>
```

## Step 3: Load Images to Cluster

### Minikube

```bash
minikube image load todo-frontend:latest
minikube image load todo-backend:latest
```

### kind

```bash
kind load docker-image todo-frontend:latest
kind load docker-image todo-backend:latest
```

### k3s

```bash
# k3s uses containerd, import images
docker save todo-frontend:latest | sudo k3s ctr images import -
docker save todo-backend:latest | sudo k3s ctr images import -
```

### Docker Desktop Kubernetes

Images are automatically available (uses Docker daemon).

### Verify Images in Cluster

**Minikube**:
```bash
minikube image ls | grep todo
```

**kind**:
```bash
docker exec -it kind-control-plane crictl images | grep todo
```

## Step 4: Deploy with Helm

### Install Application

```bash
helm install todo-app ./k8s/helm/todo-app \
  --namespace todo-app \
  --create-namespace \
  --wait \
  --timeout 10m
```

**Expected Output**:
```
NAME: todo-app
LAST DEPLOYED: <timestamp>
NAMESPACE: todo-app
STATUS: deployed
REVISION: 1
```

### Monitor Deployment

```bash
# Watch pod status
kubectl get pods -n todo-app -w

# Expected final state:
# NAME                                  READY   STATUS    RESTARTS   AGE
# postgres-statefulset-0                1/1     Running   0          2m
# backend-deployment-<hash>             1/1     Running   0          1m
# frontend-deployment-<hash>            1/1     Running   0          1m
```

Press `Ctrl+C` to stop watching.

## Step 5: Verify Deployment Health

### Check All Resources

```bash
# Check deployments
kubectl get deployments -n todo-app

# Check statefulsets
kubectl get statefulsets -n todo-app

# Check services
kubectl get services -n todo-app

# Check ingress
kubectl get ingress -n todo-app

# Check persistent volume claims
kubectl get pvc -n todo-app
```

### Check Pod Logs

```bash
# PostgreSQL logs
kubectl logs -n todo-app -l app=todo-postgres

# Backend logs
kubectl logs -n todo-app -l app=todo-backend

# Frontend logs
kubectl logs -n todo-app -l app=todo-frontend
```

### Verify Health Endpoints

```bash
# Backend health check
kubectl run -n todo-app test-pod --image=curlimages/curl --rm -it -- \
  curl http://backend-service/health

# Expected: {"status": "healthy"}
```

## Step 6: Configure Local DNS

Add this entry to your `/etc/hosts` file:

```
127.0.0.1 todo.local
```

**Windows**: `C:\Windows\System32\drivers\etc\hosts` (requires admin)
**Linux/Mac**: `/etc/hosts` (requires sudo)

### Verify DNS Resolution

```bash
ping todo.local
# Should resolve to 127.0.0.1
```

## Step 7: Access Application

### Get Ingress Address

```bash
kubectl get ingress todo-ingress -n todo-app
```

### Open in Browser

Navigate to: `http://todo.local/`

**Expected**: Frontend application loads successfully

### Test Backend API

```bash
curl http://todo.local/api/health
```

**Expected**: `{"status": "healthy"}`

## Step 8: Functional Testing

### Create a Todo

1. Open `http://todo.local/` in browser
2. Sign up for a new account
3. Create a new todo item
4. Verify it appears in the list

### Verify Data Persistence

```bash
# Delete backend pod
kubectl delete pod -n todo-app -l app=todo-backend

# Wait for new pod to start
kubectl get pods -n todo-app -w

# Refresh browser - todos should still be there
```

### Test CRUD Operations

- **Create**: Add new todo
- **Read**: View todo list
- **Update**: Mark todo as complete
- **Delete**: Remove todo

All operations should work without errors.

## Troubleshooting

### Pods Not Starting

**Check pod status**:
```bash
kubectl get pods -n todo-app
kubectl describe pod <pod-name> -n todo-app
```

**Common issues**:
- ImagePullBackOff: Image not loaded to cluster
- CrashLoopBackOff: Check logs for errors
- Pending: Insufficient resources or PVC not binding

### Ingress Not Working

**Check ingress controller**:
```bash
kubectl get pods -n ingress-nginx
```

**Check ingress resource**:
```bash
kubectl describe ingress todo-ingress -n todo-app
```

**Common issues**:
- 404: Path routing not configured correctly
- 503: Backend service has no endpoints
- Connection refused: /etc/hosts not configured

### Database Connection Errors

**Check PostgreSQL pod**:
```bash
kubectl logs -n todo-app -l app=todo-postgres
```

**Check backend logs**:
```bash
kubectl logs -n todo-app -l app=todo-backend
```

**Common issues**:
- Database not ready: Wait for postgres pod to be Running
- Invalid credentials: Check postgres-secret values
- Connection refused: Check postgres-service endpoints

### Resource Constraints

**Check resource usage**:
```bash
kubectl top nodes
kubectl top pods -n todo-app
```

**If resources insufficient**:
- Reduce resource requests in values.yaml
- Increase cluster resources (minikube start --memory=4096 --cpus=4)

## Rollback Procedure

If deployment fails or application is not working:

### Check Helm Release Status

```bash
helm status todo-app -n todo-app
helm history todo-app -n todo-app
```

### Rollback to Previous Version

```bash
helm rollback todo-app -n todo-app
```

### Verify Rollback

```bash
kubectl get pods -n todo-app
# Wait for pods to be Running

# Test application
curl http://todo.local/api/health
```

## Cleanup

### Uninstall Application

```bash
helm uninstall todo-app -n todo-app
```

### Delete Namespace

```bash
kubectl delete namespace todo-app
```

### Remove Images from Cluster

**Minikube**:
```bash
minikube image rm todo-frontend:latest
minikube image rm todo-backend:latest
```

**kind**:
```bash
docker exec -it kind-control-plane crictl rmi todo-frontend:latest
docker exec -it kind-control-plane crictl rmi todo-backend:latest
```

### Remove Local Docker Images

```bash
docker rmi todo-frontend:latest
docker rmi todo-backend:latest
```

## Validation Checklist

After deployment, verify:

- [ ] All pods in Running state
- [ ] All readiness probes passing
- [ ] Services have endpoints
- [ ] Ingress routes configured
- [ ] Frontend accessible at http://todo.local/
- [ ] Backend API accessible at http://todo.local/api/health
- [ ] Database accepting connections
- [ ] Todo CRUD operations functional
- [ ] Data persists across pod restarts
- [ ] No errors in pod logs

## Performance Metrics

Expected performance on standard development machine:

- **Deployment Time**: < 10 minutes
- **Pod Startup Time**: < 2 minutes
- **Health Check Pass Time**: < 2 minutes after pod start
- **Application Response Time**: < 500ms for API calls
- **Resource Usage**: < 2GB memory, < 2 CPU cores

## Next Steps

After successful deployment:

1. **Explore Helm**: Try upgrading with different values
2. **Test Rollback**: Practice rollback procedure
3. **Monitor Resources**: Use `kubectl top` to monitor usage
4. **Scale Components**: Try scaling frontend/backend replicas
5. **Experiment**: Modify configurations and redeploy

## Agent Execution Notes

This quickstart is designed for both human operators and AI agents:

- **Human Operators**: Follow steps manually, troubleshoot as needed
- **AI Agents**: Execute steps programmatically, capture output, validate success criteria

Agents should:
- Validate each step before proceeding
- Capture and log all command output
- Detect failures and trigger rollback
- Report status at each checkpoint
- Generate deployment health report at completion

## Support

For issues or questions:
- Check pod logs: `kubectl logs -n todo-app <pod-name>`
- Check events: `kubectl get events -n todo-app --sort-by='.lastTimestamp'`
- Review contracts: See `contracts/` directory for detailed specifications
- Consult plan: See `plan.md` for architecture decisions
