<!-- SYNC IMPACT REPORT
Version change: 2.0.0 → 3.0.0
Modified principles:
- Removed: "MCP-First Architecture" (Phase III specific)
- Removed: "Cohere API Exclusivity" (Phase III specific)
- Removed: "Agent Tool-Calling Discipline" (Phase III specific)
- Removed: "Stateless Backend with Persistent State" (Phase III specific)
- Removed: "Natural Language Intent Mapping" (Phase III specific)
- Removed: "Conversational UX Standards" (Phase III specific)
- Removed: "Database Integrity" (Phase III specific)
- Added: "Infrastructure as Code (IaC) Mandate"
- Added: "Kubernetes-Native Deployment"
- Added: "Agent-Driven Infrastructure Operations"
- Added: "Spec-Driven Infrastructure Development"
- Added: "Local-First Deployment Strategy"
- Added: "Container Orchestration Discipline"
- Added: "Declarative Configuration Management"
Added sections:
- PROJECT IDENTITY section with Phase IV objectives
- INFRASTRUCTURE ARCHITECTURE RULES with Kubernetes/Docker stack
- AGENT INFRASTRUCTURE BEHAVIOR RULES with IaC operations
- DEPLOYMENT SPECIFICATIONS with Kubernetes manifests
Removed sections:
- MCP Tool Specifications (Phase III specific)
- Agent Behavior Rules (conversational AI specific)
- AI/Conversational Requirements (Phase III specific)
Templates requiring updates:
- .specify/templates/plan-template.md ⚠ pending (needs Kubernetes architecture guidance)
- .specify/templates/spec-template.md ⚠ pending (needs infrastructure requirements structure)
- .specify/templates/tasks-template.md ⚠ pending (needs Kubernetes deployment tasks)
- .specify/templates/commands/*.md ⚠ pending (needs Phase IV context)
Runtime docs requiring updates:
- README.md ⚠ pending (needs Phase IV architecture overview)
- SETUP.md ⚠ pending (needs Kubernetes setup instructions)
Follow-up TODOs:
- Update all templates to reflect Kubernetes-native architecture
- Document local Kubernetes setup (minikube/kind/k3s)
- Create Kubernetes manifest templates
- Update agent behavior examples for infrastructure operations
-->

# Todo Application (Phase IV – Local Kubernetes Deployment) Constitution

## Core Principles

### I. Infrastructure as Code (IaC) Mandate
All infrastructure definitions MUST be expressed as declarative code artifacts. Manual infrastructure changes are strictly prohibited. All Kubernetes resources, configurations, and deployment specifications must be version-controlled and reproducible. Agents must generate and modify infrastructure code only—never execute imperative commands that leave no audit trail.

**Rationale**: IaC ensures reproducibility, auditability, and version control for all infrastructure changes. This enables rollback, peer review, and consistent environments across deployments.

### II. Kubernetes-Native Deployment
All application components MUST be deployed as Kubernetes resources (Deployments, Services, ConfigMaps, Secrets, Ingress). Direct container execution (docker run) or VM-based deployment is prohibited. The system must leverage Kubernetes primitives for orchestration, scaling, health checks, and service discovery.

**Rationale**: Kubernetes provides standardized orchestration, self-healing, and declarative management. Native Kubernetes deployment ensures portability and operational consistency.

### III. Agent-Driven Infrastructure Operations
All infrastructure provisioning, configuration, and deployment tasks MUST be performed by AI agents following specifications. Human operators act only as specification authors and reviewers—never as direct executors. Agents must validate specifications, generate manifests, apply configurations, and verify deployments autonomously.

**Rationale**: Agent-driven operations ensure consistency, reduce human error, and enable full automation. Specifications become the single source of truth, with agents as the execution layer.

### IV. Spec-Driven Infrastructure Development
All infrastructure work MUST begin with a specification document defining requirements, architecture, and acceptance criteria. Agents must not proceed with implementation until specifications are reviewed and approved. Specifications must be technology-agnostic at the requirements level, with technical decisions documented in the implementation plan.

**Rationale**: Spec-driven development ensures alignment between requirements and implementation. It enables review before execution and provides clear documentation of intent.

### V. Local-First Deployment Strategy
The system MUST be deployable on local Kubernetes clusters (minikube, kind, k3s, Docker Desktop Kubernetes) without external dependencies. Cloud-specific resources (managed databases, load balancers, cloud storage) are prohibited. All services must run within the local cluster using standard Kubernetes resources.

**Rationale**: Local-first deployment enables development, testing, and demonstration without cloud costs or external dependencies. It ensures portability and simplifies onboarding.

### VI. Container Orchestration Discipline
All application components MUST be containerized using Docker with multi-stage builds for optimization. Container images must be built locally and loaded into the local cluster registry. Agents must generate Dockerfiles following best practices (minimal base images, non-root users, layer caching, security scanning).

**Rationale**: Proper containerization ensures consistency, security, and efficiency. Multi-stage builds reduce image size and attack surface.

### VII. Declarative Configuration Management
All configuration MUST be managed through Kubernetes ConfigMaps and Secrets. Environment-specific values must be externalized from container images. Agents must generate configuration manifests and ensure proper secret handling (base64 encoding, no plaintext secrets in version control).

**Rationale**: Declarative configuration enables environment portability and secure secret management. Externalized configuration prevents hardcoded values and enables runtime updates.

## Project Identity

**Project Name**: Todo Application (Phase IV – Local Kubernetes Deployment)

**Objective**: Deploy the Todo application (frontend, backend, database) on a local Kubernetes cluster using spec-driven, agent-executed infrastructure operations. Demonstrate full cloud-native deployment patterns in a local environment.

**Core Capabilities**:
- Kubernetes-native deployment of all application components
- Local cluster provisioning and configuration
- Containerized application services with health checks
- Service discovery and internal networking
- Persistent storage for database
- Ingress routing for external access
- Agent-driven infrastructure operations

## Infrastructure Architecture Rules

The system MUST follow this architecture:

**Local Kubernetes Cluster**:
- Minikube, kind, k3s, or Docker Desktop Kubernetes
- Single-node cluster for development/demo
- Local container registry or image loading
- Ingress controller enabled (nginx-ingress or traefik)

**Application Components**:
- **Frontend**: Next.js application containerized and deployed as Kubernetes Deployment + Service
- **Backend**: FastAPI application containerized and deployed as Kubernetes Deployment + Service
- **Database**: PostgreSQL deployed as StatefulSet with PersistentVolumeClaim
- **Ingress**: HTTP routing to frontend and backend services

**Kubernetes Resources**:
- Namespaces: `todo-app` for application components
- Deployments: frontend-deployment, backend-deployment
- StatefulSet: postgres-statefulset
- Services: frontend-service (ClusterIP), backend-service (ClusterIP), postgres-service (ClusterIP)
- ConfigMaps: frontend-config, backend-config
- Secrets: postgres-secret, backend-secret
- PersistentVolumeClaim: postgres-pvc
- Ingress: todo-ingress (routes to frontend and backend)

**Container Images**:
- Frontend: `todo-frontend:latest` (Node.js 20 Alpine base)
- Backend: `todo-backend:latest` (Python 3.11 Alpine base)
- Database: `postgres:16-alpine` (official PostgreSQL image)

**Networking**:
- Frontend accessible via Ingress at `http://todo.local/`
- Backend accessible via Ingress at `http://todo.local/api/`
- Internal service-to-service communication via ClusterIP Services
- Database accessible only within cluster (no external exposure)

**Storage**:
- PostgreSQL data persisted via PersistentVolumeClaim
- Local storage class (hostPath or local-path-provisioner)
- Minimum 1Gi storage for database

**Prohibited**:
- Cloud-specific resources (AWS RDS, GCP Cloud SQL, Azure Database)
- External load balancers (use Ingress instead)
- Cloud storage (S3, GCS, Azure Blob)
- Managed Kubernetes services (EKS, GKE, AKS) for Phase IV

## Deployment Specifications

All Kubernetes manifests must follow these contracts:

**Frontend Deployment**:
- Replicas: 1 (local deployment)
- Container port: 3000
- Environment variables from ConfigMap: `NEXT_PUBLIC_API_URL`
- Health checks: readinessProbe on `/`, livenessProbe on `/`
- Resource limits: 256Mi memory, 200m CPU

**Backend Deployment**:
- Replicas: 1 (local deployment)
- Container port: 8002
- Environment variables from ConfigMap: `DATABASE_URL`, `JWT_SECRET` (from Secret)
- Health checks: readinessProbe on `/health`, livenessProbe on `/health`
- Resource limits: 512Mi memory, 500m CPU

**PostgreSQL StatefulSet**:
- Replicas: 1 (single instance for local)
- Container port: 5432
- Environment variables from Secret: `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`
- PersistentVolumeClaim: 1Gi storage
- Resource limits: 512Mi memory, 500m CPU

**Services**:
- All services use ClusterIP type (internal only)
- Frontend service: port 80 → targetPort 3000
- Backend service: port 80 → targetPort 8002
- PostgreSQL service: port 5432 → targetPort 5432

**Ingress**:
- Host: `todo.local` (requires /etc/hosts entry)
- Paths:
  - `/` → frontend-service:80
  - `/api/` → backend-service:80
- Ingress class: nginx or traefik

**Rules**:
- All manifests must include labels: `app`, `component`, `version`
- All manifests must include namespace: `todo-app`
- All Secrets must use base64 encoding (never plaintext)
- All containers must run as non-root user (securityContext)
- All deployments must include resource requests and limits

## Agent Infrastructure Behavior Rules

Agents MUST follow these infrastructure operation patterns:

**Specification Review**:
- Read and validate infrastructure specification before proceeding
- Identify missing requirements and request clarification
- Verify compliance with constitution principles
- Document technical decisions in implementation plan

**Manifest Generation**:
- Generate Kubernetes YAML manifests from specifications
- Follow Kubernetes API conventions and best practices
- Include all required fields (apiVersion, kind, metadata, spec)
- Validate manifests with `kubectl --dry-run=client`

**Dockerfile Creation**:
- Generate multi-stage Dockerfiles for frontend and backend
- Use minimal base images (Alpine Linux preferred)
- Run containers as non-root user
- Optimize layer caching and minimize image size
- Include health check instructions

**Deployment Execution**:
- Apply manifests in dependency order (namespace → secrets → configmaps → statefulsets → deployments → services → ingress)
- Verify resource creation with `kubectl get` and `kubectl describe`
- Wait for rollout completion with `kubectl rollout status`
- Validate pod health with `kubectl get pods` and logs

**Error Handling**:
- Manifest validation errors → Fix and regenerate
- Image build errors → Debug Dockerfile and rebuild
- Pod CrashLoopBackOff → Check logs and fix configuration
- Service unreachable → Verify service/pod selectors and networking

**Behavioral Constraints**:
- Always generate manifests before applying (no imperative commands)
- Always validate manifests with dry-run before applying
- Always check resource status after applying
- Always capture and report errors with context
- Never apply manifests without specification approval
- Never modify running resources imperatively (use declarative updates)

## Technology Constraints

**Required Technologies**:
- Kubernetes 1.28+ (local cluster: minikube/kind/k3s/Docker Desktop)
- Docker 24+ (container runtime and image building)
- kubectl (Kubernetes CLI)
- Helm 3+ (optional, for package management)
- Ingress controller (nginx-ingress or traefik)

**Container Base Images**:
- Frontend: `node:20-alpine`
- Backend: `python:3.11-alpine`
- Database: `postgres:16-alpine`

**Kubernetes API Version**:
- Deployment: `apps/v1`
- Service: `v1`
- ConfigMap: `v1`
- Secret: `v1`
- StatefulSet: `apps/v1`
- PersistentVolumeClaim: `v1`
- Ingress: `networking.k8s.io/v1`

**Prohibited Technologies**:
- Cloud-managed Kubernetes (EKS, GKE, AKS) for Phase IV
- Cloud-specific resources (RDS, Cloud SQL, S3, etc.)
- Docker Compose (use Kubernetes manifests instead)
- VM-based deployment (use containers only)
- Imperative kubectl commands for resource creation (use declarative manifests)

Agents must not introduce technologies outside this stack without explicit constitutional amendment.

## Security and Configuration Rules

**Secret Management**:
- All secrets must be stored in Kubernetes Secret resources
- Secrets must be base64-encoded in manifests
- Never commit plaintext secrets to version control
- Use `.env.example` files with placeholder values for documentation

**Container Security**:
- All containers must run as non-root user (UID > 1000)
- All containers must have read-only root filesystem where possible
- All containers must drop unnecessary capabilities
- All images must be scanned for vulnerabilities (trivy or similar)

**Network Security**:
- Database must not be exposed outside the cluster
- Backend must only be accessible via Ingress (not NodePort/LoadBalancer)
- Frontend must only be accessible via Ingress
- Use NetworkPolicies to restrict pod-to-pod communication (optional for Phase IV)

**Resource Management**:
- All pods must have resource requests and limits defined
- Resource limits must prevent resource exhaustion
- Use namespace resource quotas to prevent cluster overload (optional for Phase IV)

**Configuration Validation**:
- All manifests must pass `kubectl --dry-run=client` validation
- All manifests must pass `kubectl --dry-run=server` validation
- All Dockerfiles must pass `hadolint` linting (optional but recommended)
- All images must be built successfully before deployment

## Governance

**Amendment Process**:
- Constitutional amendments require documentation of change rationale
- Version must be incremented according to semantic versioning:
  - MAJOR: Backward incompatible changes (architecture, removed principles)
  - MINOR: New principles or sections added
  - PATCH: Clarifications, wording improvements, typo fixes
- All amendments must update the Sync Impact Report
- Dependent templates and documentation must be updated to reflect changes

**Compliance Review**:
- All implementation work must verify compliance with these principles
- All Kubernetes manifests must be audited for security and best practices
- All Dockerfiles must be reviewed for optimization and security
- All deployments must be validated against specifications

**Versioning Policy**:
- Constitution version follows semantic versioning (MAJOR.MINOR.PATCH)
- Each amendment must document version change rationale
- Ratification date remains constant (original adoption date)
- Last amended date updates with each change

**Enforcement**:
- This constitution supersedes all other practices and guidelines
- Violations must be corrected before deployment approval
- Agents must reference this constitution when making infrastructure decisions
- All infrastructure changes must include constitutional compliance verification

---

**Version**: 3.0.0 | **Ratified**: 2026-01-31 | **Last Amended**: 2026-02-11
