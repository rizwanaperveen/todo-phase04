# ConfigMaps and Secrets Contract

**Resource Types**: ConfigMap, Secret
**API Version**: v1
**Purpose**: Manage application configuration and sensitive data

## ConfigMaps

### Frontend ConfigMap

**Metadata**:
- **Name**: `frontend-config`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-frontend`
  - `component`: `config`
  - `managed-by`: `helm`

**Data**:
```yaml
NEXT_PUBLIC_API_URL: "http://todo.local/api"
```

**Usage**:
- Injected into frontend-deployment as environment variable
- Configures frontend to communicate with backend via ingress

**Validation**:
- [ ] Value is valid URL format
- [ ] URL matches ingress configuration
- [ ] Frontend can reach backend at this URL

---

### Backend ConfigMap

**Metadata**:
- **Name**: `backend-config`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-backend`
  - `component`: `config`
  - `managed-by`: `helm`

**Data**:
```yaml
# Note: DATABASE_URL is constructed in deployment from secret values
# This ConfigMap can hold other non-sensitive backend config
LOG_LEVEL: "INFO"
CORS_ORIGINS: "http://todo.local"
```

**Usage**:
- Injected into backend-deployment as environment variables
- Configures backend logging and CORS

**Validation**:
- [ ] LOG_LEVEL is valid (DEBUG, INFO, WARNING, ERROR)
- [ ] CORS_ORIGINS matches frontend URL

---

## Secrets

### PostgreSQL Secret

**Metadata**:
- **Name**: `postgres-secret`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-postgres`
  - `component`: `secret`
  - `managed-by`: `helm`
- **Type**: `Opaque`

**Data** (base64-encoded):
```yaml
POSTGRES_USER: <base64-encoded-value>
POSTGRES_PASSWORD: <base64-encoded-value>
POSTGRES_DB: <base64-encoded-value>
```

**Plaintext Values** (for agent generation):
- `POSTGRES_USER`: `postgres`
- `POSTGRES_PASSWORD`: `<generated-secure-password>` (min 16 chars, alphanumeric + special)
- `POSTGRES_DB`: `tododb`

**Usage**:
- Injected into postgres-statefulset as environment variables
- Used by backend-deployment to construct DATABASE_URL

**Security Requirements**:
- Password must be randomly generated (not hardcoded)
- Minimum 16 characters with mixed case, numbers, special chars
- Never commit plaintext secrets to version control
- Base64 encode all values before creating secret

**Validation**:
- [ ] All keys present (POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_DB)
- [ ] Values are base64-encoded
- [ ] Password meets complexity requirements
- [ ] Secret not visible in logs or kubectl describe output

---

### Backend Secret

**Metadata**:
- **Name**: `backend-secret`
- **Namespace**: `todo-app`
- **Labels**:
  - `app`: `todo-backend`
  - `component`: `secret`
  - `managed-by`: `helm`
- **Type**: `Opaque`

**Data** (base64-encoded):
```yaml
JWT_SECRET: <base64-encoded-value>
```

**Plaintext Values** (for agent generation):
- `JWT_SECRET`: `<generated-secure-secret>` (min 32 chars, alphanumeric)

**Usage**:
- Injected into backend-deployment as environment variable
- Used for JWT token signing and verification

**Security Requirements**:
- Secret must be randomly generated (not hardcoded)
- Minimum 32 characters with mixed case and numbers
- Never commit plaintext secrets to version control
- Base64 encode before creating secret

**Validation**:
- [ ] JWT_SECRET key present
- [ ] Value is base64-encoded
- [ ] Secret meets length and complexity requirements
- [ ] Secret not visible in logs or kubectl describe output

---

## Secret Generation

Agents must generate secure random secrets using cryptographically secure methods:

**Python Example**:
```python
import secrets
import base64

# Generate PostgreSQL password
postgres_password = secrets.token_urlsafe(24)  # 32 chars base64
postgres_password_b64 = base64.b64encode(postgres_password.encode()).decode()

# Generate JWT secret
jwt_secret = secrets.token_hex(32)  # 64 chars hex
jwt_secret_b64 = base64.b64encode(jwt_secret.encode()).decode()
```

**Bash Example**:
```bash
# Generate PostgreSQL password
POSTGRES_PASSWORD=$(openssl rand -base64 24)
POSTGRES_PASSWORD_B64=$(echo -n "$POSTGRES_PASSWORD" | base64)

# Generate JWT secret
JWT_SECRET=$(openssl rand -hex 32)
JWT_SECRET_B64=$(echo -n "$JWT_SECRET" | base64)
```

---

## Dependencies

**Required Resources** (must exist before deployment):
- Namespace: `todo-app`

**Consumed By**:
- ConfigMaps: frontend-deployment, backend-deployment
- Secrets: postgres-statefulset, backend-deployment

---

## Validation Criteria

**Pre-Deployment**:
- [ ] Namespace `todo-app` exists
- [ ] Secrets generated with secure random values
- [ ] All values base64-encoded

**Post-Deployment**:
- [ ] ConfigMaps created successfully
- [ ] Secrets created successfully
- [ ] ConfigMaps visible: `kubectl get configmap -n todo-app`
- [ ] Secrets visible: `kubectl get secret -n todo-app`
- [ ] Secret data not exposed: `kubectl describe secret postgres-secret -n todo-app` (shows keys but not values)

**Usage Validation**:
- [ ] Frontend deployment references frontend-config
- [ ] Backend deployment references backend-config and backend-secret
- [ ] PostgreSQL statefulset references postgres-secret
- [ ] Environment variables injected correctly into pods

---

## Error Handling

**Secret Not Found**:
- Cause: Secret not created before deployment
- Resolution: Create secrets before deploying workloads

**Invalid Base64 Encoding**:
- Cause: Values not properly base64-encoded
- Resolution: Re-encode values using base64 command or library

**Environment Variable Not Set**:
- Cause: ConfigMap/Secret key mismatch or missing reference
- Resolution: Verify key names match between resource and deployment

**Permission Denied**:
- Cause: Pod service account lacks permission to read secrets
- Resolution: Verify RBAC permissions (default service account should have access)

---

## Agent Responsibilities

**Kubernetes Agent**:
- Generate secure random secrets using cryptographic libraries
- Base64-encode all secret values
- Generate ConfigMap and Secret manifests from specification
- Validate with: `kubectl apply --dry-run=client -f configmaps-secrets.yaml`
- Apply: `kubectl apply -f configmaps-secrets.yaml -n todo-app`
- Verify resources created successfully
- Never log plaintext secret values

**Helm Agent**:
- Include ConfigMaps and Secrets in Helm chart templates
- Parameterize non-sensitive config via values.yaml
- Generate secrets during helm install (using lookup function or external secret generator)
- Store generated secrets in Helm release metadata for consistency

**Cluster Intelligence Agent**:
- Verify all required ConfigMaps and Secrets exist
- Check that secrets are not exposed in logs or events
- Validate environment variable injection into pods
- Report any missing or misconfigured config/secrets

---

## Security Best Practices

1. **Never commit plaintext secrets to version control**
2. **Use `.gitignore` to exclude secret files**
3. **Rotate secrets regularly** (not automated in Phase IV)
4. **Use external secret management** (future: Vault, Sealed Secrets)
5. **Limit secret access** via RBAC
6. **Audit secret access** (future: enable audit logging)
7. **Encrypt secrets at rest** (enabled by default in most clusters)

---

## Helm Values Integration

ConfigMaps and Secrets can be parameterized in `values.yaml`:

```yaml
frontend:
  config:
    apiUrl: "http://todo.local/api"

backend:
  config:
    logLevel: "INFO"
    corsOrigins: "http://todo.local"

postgres:
  # Secrets generated automatically, not in values.yaml
  database: "tododb"
  user: "postgres"
```

Secrets are generated during `helm install` and stored in release metadata for consistency across upgrades.
