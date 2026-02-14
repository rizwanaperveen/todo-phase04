# Helm Chart Structure Contract

**Chart Name**: `todo-app`
**Chart Version**: `1.0.0`
**App Version**: `1.0.0`
**Purpose**: Package all Kubernetes resources for versioned deployment and release management

## Chart Directory Structure

```
k8s/helm/todo-app/
├── Chart.yaml                 # Chart metadata
├── values.yaml                # Default configuration values
├── templates/                 # Kubernetes manifest templates
│   ├── _helpers.tpl          # Template helpers and functions
│   ├── namespace.yaml        # Namespace resource
│   ├── configmap.yaml        # ConfigMaps (frontend, backend)
│   ├── secrets.yaml          # Secrets (postgres, backend)
│   ├── postgres-pvc.yaml     # PersistentVolumeClaim for database
│   ├── postgres-statefulset.yaml  # PostgreSQL StatefulSet
│   ├── postgres-service.yaml     # PostgreSQL Service
│   ├── backend-deployment.yaml   # Backend Deployment
│   ├── backend-service.yaml      # Backend Service
│   ├── frontend-deployment.yaml  # Frontend Deployment
│   ├── frontend-service.yaml     # Frontend Service
│   └── ingress.yaml              # Ingress resource
├── .helmignore               # Files to ignore during packaging
└── README.md                 # Chart documentation
```

## Chart.yaml

```yaml
apiVersion: v2
name: todo-app
description: A Helm chart for deploying the Todo application to Kubernetes
type: application
version: 1.0.0
appVersion: "1.0.0"
keywords:
  - todo
  - kubernetes
  - phase-iv
maintainers:
  - name: AI Agent
    email: agent@example.com
```

## values.yaml Structure

```yaml
# Global settings
global:
  namespace: todo-app
  environment: local
  phase: iv

# Frontend configuration
frontend:
  enabled: true
  replicaCount: 1
  image:
    repository: todo-frontend
    tag: latest
    pullPolicy: IfNotPresent
  service:
    type: ClusterIP
    port: 80
    targetPort: 3000
  resources:
    requests:
      memory: "128Mi"
      cpu: "100m"
    limits:
      memory: "256Mi"
      cpu: "200m"
  config:
    apiUrl: "http://todo.local/api"
  probes:
    readiness:
      initialDelaySeconds: 10
      periodSeconds: 5
    liveness:
      initialDelaySeconds: 15
      periodSeconds: 10

# Backend configuration
backend:
  enabled: true
  replicaCount: 1
  image:
    repository: todo-backend
    tag: latest
    pullPolicy: IfNotPresent
  service:
    type: ClusterIP
    port: 80
    targetPort: 8002
  resources:
    requests:
      memory: "256Mi"
      cpu: "250m"
    limits:
      memory: "512Mi"
      cpu: "500m"
  config:
    logLevel: "INFO"
    corsOrigins: "http://todo.local"
  probes:
    readiness:
      initialDelaySeconds: 30
      periodSeconds: 5
    liveness:
      initialDelaySeconds: 45
      periodSeconds: 10

# PostgreSQL configuration
postgres:
  enabled: true
  replicaCount: 1
  image:
    repository: postgres
    tag: 16-alpine
    pullPolicy: IfNotPresent
  service:
    type: ClusterIP
    port: 5432
  resources:
    requests:
      memory: "256Mi"
      cpu: "250m"
    limits:
      memory: "512Mi"
      cpu: "500m"
  persistence:
    enabled: true
    storageClass: "standard"
    size: "1Gi"
  database: "tododb"
  user: "postgres"
  # Password generated automatically during install
  probes:
    readiness:
      initialDelaySeconds: 30
      periodSeconds: 5
    liveness:
      initialDelaySeconds: 45
      periodSeconds: 10

# Ingress configuration
ingress:
  enabled: true
  className: "nginx"
  host: "todo.local"
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: "/"
    nginx.ingress.kubernetes.io/ssl-redirect: "false"
  paths:
    frontend: "/"
    backend: "/api"

# Security settings
securityContext:
  runAsNonRoot: true
  fsGroup: 1000
  frontend:
    runAsUser: 1000
  backend:
    runAsUser: 1000
  postgres:
    runAsUser: 999
```

## Template Helpers (_helpers.tpl)

```yaml
{{/*
Expand the name of the chart.
*/}}
{{- define "todo-app.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "todo-app.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "todo-app.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "todo-app.labels" -}}
helm.sh/chart: {{ include "todo-app.chart" . }}
{{ include "todo-app.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
phase: {{ .Values.global.phase }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "todo-app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "todo-app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Generate secure random password
*/}}
{{- define "todo-app.postgresPassword" -}}
{{- $secret := lookup "v1" "Secret" .Values.global.namespace "postgres-secret" }}
{{- if $secret }}
{{- index $secret.data "POSTGRES_PASSWORD" }}
{{- else }}
{{- randAlphaNum 24 | b64enc }}
{{- end }}
{{- end }}

{{/*
Generate JWT secret
*/}}
{{- define "todo-app.jwtSecret" -}}
{{- $secret := lookup "v1" "Secret" .Values.global.namespace "backend-secret" }}
{{- if $secret }}
{{- index $secret.data "JWT_SECRET" }}
{{- else }}
{{- randAlphaNum 32 | b64enc }}
{{- end }}
{{- end }}
```

## Helm Commands

### Install
```bash
helm install todo-app ./k8s/helm/todo-app \
  --namespace todo-app \
  --create-namespace \
  --wait \
  --timeout 10m
```

### Upgrade
```bash
helm upgrade todo-app ./k8s/helm/todo-app \
  --namespace todo-app \
  --wait \
  --timeout 10m
```

### Rollback
```bash
# List releases
helm list -n todo-app

# Rollback to previous version
helm rollback todo-app -n todo-app

# Rollback to specific revision
helm rollback todo-app 1 -n todo-app
```

### Uninstall
```bash
helm uninstall todo-app -n todo-app
```

### Dry Run (Validation)
```bash
helm install todo-app ./k8s/helm/todo-app \
  --namespace todo-app \
  --dry-run \
  --debug
```

### Template Rendering (Preview)
```bash
helm template todo-app ./k8s/helm/todo-app \
  --namespace todo-app
```

## Parameterization Examples

### Custom Values File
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

Install with custom values:
```bash
helm install todo-app ./k8s/helm/todo-app \
  --namespace todo-app \
  --values custom-values.yaml
```

### Command-Line Overrides
```bash
helm install todo-app ./k8s/helm/todo-app \
  --namespace todo-app \
  --set frontend.replicaCount=2 \
  --set backend.config.logLevel=DEBUG
```

## Release Management

### Version Tracking
- Chart version increments with infrastructure changes
- App version tracks application code version
- Helm maintains release history for rollback

### Release History
```bash
# View release history
helm history todo-app -n todo-app

# Output:
# REVISION  UPDATED                   STATUS      CHART           APP VERSION  DESCRIPTION
# 1         Mon Feb 11 10:00:00 2026  deployed    todo-app-1.0.0  1.0.0        Install complete
```

### Rollback Strategy
1. Identify failed release: `helm list -n todo-app`
2. Check release history: `helm history todo-app -n todo-app`
3. Rollback to previous: `helm rollback todo-app -n todo-app`
4. Verify rollback: `kubectl get pods -n todo-app`

## Validation Criteria

**Pre-Install**:
- [ ] Chart directory structure complete
- [ ] Chart.yaml has valid metadata
- [ ] values.yaml has all required parameters
- [ ] All templates are valid YAML
- [ ] Dry-run succeeds: `helm install --dry-run`

**Post-Install**:
- [ ] Release created: `helm list -n todo-app`
- [ ] All resources created: `kubectl get all -n todo-app`
- [ ] All pods running: `kubectl get pods -n todo-app`
- [ ] Application accessible via ingress

**Upgrade Validation**:
- [ ] Upgrade completes without errors
- [ ] No downtime during rolling update
- [ ] Application remains accessible
- [ ] Data persists across upgrade

**Rollback Validation**:
- [ ] Rollback completes successfully
- [ ] Previous version pods running
- [ ] Application functional
- [ ] Data intact

## Agent Responsibilities

**Helm Agent**:
- Generate Chart.yaml with metadata
- Generate values.yaml with all parameters
- Generate _helpers.tpl with template functions
- Generate all template files from contracts
- Validate chart structure: `helm lint ./k8s/helm/todo-app`
- Package chart: `helm package ./k8s/helm/todo-app`
- Install release: `helm install todo-app ./k8s/helm/todo-app -n todo-app`
- Monitor release status: `helm status todo-app -n todo-app`
- Execute rollback if deployment fails

**Kubernetes Agent**:
- Verify all resources created by Helm
- Monitor pod status during rollout
- Validate resource configurations
- Report any deployment issues

**Cluster Intelligence Agent**:
- Analyze Helm release status
- Check for failed resources
- Validate resource dependencies
- Recommend rollback if critical failures detected

## Best Practices

1. **Versioning**: Increment chart version for any infrastructure change
2. **Parameterization**: Use values.yaml for all configurable parameters
3. **Secrets**: Generate secrets during install, persist in release metadata
4. **Dependencies**: Define resource dependencies in templates (wait-for patterns)
5. **Rollback**: Always test rollback procedure before production
6. **Documentation**: Keep README.md updated with chart usage
7. **Validation**: Run `helm lint` and `--dry-run` before install
8. **Testing**: Use `helm test` for post-install validation (future enhancement)

## Future Enhancements

- Helm hooks for pre/post-install actions
- Helm tests for automated validation
- Chart dependencies for external services
- Multi-environment values files (dev, staging, prod)
- Chart repository for distribution
- Automated chart versioning in CI/CD
