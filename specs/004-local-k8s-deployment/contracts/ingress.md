# Ingress Contract

**Resource Type**: Ingress
**API Version**: networking.k8s.io/v1
**Purpose**: Route external HTTP traffic to frontend and backend services

## Specification Requirements

### Metadata

- **Name**: `todo-ingress`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo`
  - `component`: `ingress`
  - `managed-by`: `helm`
- **Annotations**:
  - `nginx.ingress.kubernetes.io/rewrite-target`: `/` (for path-based routing)
  - `nginx.ingress.kubernetes.io/ssl-redirect`: `false` (no SSL for local)

### Ingress Spec

**IngressClassName**: `nginx` (or cluster default ingress controller)

**Rules**:

#### Rule 1: Frontend Routing
- **Host**: `todo.local`
- **HTTP Paths**:
  - **Path**: `/`
    - **PathType**: `Prefix`
    - **Backend**:
      - **Service**:
        - `name`: `frontend-service`
        - `port`: 80

#### Rule 2: Backend API Routing
- **Host**: `todo.local`
- **HTTP Paths**:
  - **Path**: `/api`
    - **PathType**: `Prefix`
    - **Backend**:
      - **Service**:
        - `name`: `backend-service`
        - `port`: 80

## Dependencies

**Required Resources** (must exist before deployment):
- Namespace: `todo-app`
- Service: `frontend-service`
- Service: `backend-service`
- Ingress Controller: nginx-ingress (or traefik) enabled in cluster

**External Dependencies**:
- `/etc/hosts` entry: `127.0.0.1 todo.local` (for local access)

## Validation Criteria

**Pre-Deployment**:
- [ ] Ingress controller is running in cluster
- [ ] Service `frontend-service` exists and has endpoints
- [ ] Service `backend-service` exists and has endpoints
- [ ] Namespace `todo-app` exists

**Post-Deployment**:
- [ ] Ingress created successfully
- [ ] Ingress has address assigned: `kubectl get ingress todo-ingress -n todo-app`
- [ ] `/etc/hosts` configured with `127.0.0.1 todo.local`

**Routing Validation**:
- [ ] `curl http://todo.local/` returns frontend HTML (200 OK)
- [ ] `curl http://todo.local/api/health` returns backend health response (200 OK)
- [ ] Browser access to `http://todo.local/` loads frontend application
- [ ] Frontend can communicate with backend via `/api/` path

## Ingress Controller Setup

### Minikube
```bash
minikube addons enable ingress
```

### kind
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
```

### k3s
Ingress controller (Traefik) is enabled by default.

### Docker Desktop Kubernetes
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/cloud/deploy.yaml
```

## /etc/hosts Configuration

Add this entry to `/etc/hosts`:
```
127.0.0.1 todo.local
```

**Windows**: `C:\Windows\System32\drivers\etc\hosts`
**Linux/Mac**: `/etc/hosts`

## Error Handling

**Ingress Has No Address**:
- Cause: Ingress controller not running
- Resolution: Enable ingress addon for your cluster type (see setup above)

**404 Not Found**:
- Cause: Path routing not working or service not found
- Resolution: Verify service names and ports, check ingress controller logs

**503 Service Unavailable**:
- Cause: Backend service has no endpoints
- Resolution: Verify pods are running and ready, check service selectors

**Connection Refused**:
- Cause: Ingress controller not accessible or /etc/hosts not configured
- Resolution: Verify ingress controller is running, check /etc/hosts entry

**Path Rewriting Issues**:
- Cause: Backend expects `/api/health` but receives `/health`
- Resolution: Adjust rewrite-target annotation or backend path handling

## Testing

### Frontend Access
```bash
curl -v http://todo.local/
# Expected: 200 OK, HTML content
```

### Backend API Access
```bash
curl -v http://todo.local/api/health
# Expected: 200 OK, {"status": "healthy"}
```

### Browser Access
Open browser to `http://todo.local/` and verify:
- Frontend loads successfully
- Can create, view, update, delete todos
- API calls to backend work (check browser network tab)

## Agent Responsibilities

**Kubernetes Agent**:
- Generate this ingress manifest from specification
- Validate with: `kubectl apply --dry-run=client -f ingress.yaml`
- Apply: `kubectl apply -f ingress.yaml -n todo-app`
- Verify ingress has address assigned
- Test routing to both frontend and backend

**Helm Agent**:
- Include ingress in Helm chart templates
- Parameterize host, paths, and ingress class via values.yaml
- Install as part of release

**Cluster Intelligence Agent**:
- Verify ingress controller is running
- Check ingress address assignment
- Test HTTP routing to all paths
- Report any routing failures
- Validate /etc/hosts configuration (inform user if missing)

## Security Considerations

**Phase IV (Local)**:
- No SSL/TLS (HTTP only)
- No authentication at ingress level
- Host-based routing only (todo.local)

**Future Phases** (Production):
- Enable SSL/TLS with cert-manager
- Add authentication/authorization at ingress level
- Use real domain names
- Rate limiting and DDoS protection
