---

description: "Task list for Phase IV local Kubernetes deployment"
---

# Tasks: Local Kubernetes Deployment

**Input**: Design documents from `/specs/004-local-k8s-deployment/`
**Prerequisites**: plan.md (required), spec.md (required), data-model.md, contracts/, quickstart.md

**Tests**: Tests are NOT requested in the feature specification. This is infrastructure deployment focused on generating and applying Kubernetes manifests.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each deployment capability.

**Constitution Compliance**: All tasks must adhere to project constitution principles:
- [ ] Infrastructure as Code (IaC) Mandate: All infrastructure as declarative code (Principle I)
- [ ] Kubernetes-Native Deployment: All components as Kubernetes resources (Principle II)
- [ ] Agent-Driven Infrastructure Operations: Agents perform all infrastructure tasks (Principle III)
- [ ] Spec-Driven Infrastructure Development: Specifications before implementation (Principle IV)
- [ ] Local-First Deployment Strategy: Deployable on local Kubernetes clusters (Principle V)
- [ ] Container Orchestration Discipline: Proper containerization with Docker (Principle VI)
- [ ] Declarative Configuration Management: ConfigMaps and Secrets for configuration (Principle VII)
- [ ] Technology stack constraints followed (Required Technologies section)
- [ ] Security and configuration rules implemented (Security and Configuration Rules section)

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **Infrastructure deployment**: `k8s/` at repository root
- Paths shown below use this structure:
  - `k8s/dockerfiles/` - Dockerfile definitions
  - `k8s/helm/todo-app/` - Helm chart
  - `k8s/scripts/` - Deployment automation scripts

---

## Phase 1: Setup (Infrastructure Initialization)

**Purpose**: Create directory structure and initialize Helm chart

- [ ] T001 Create k8s directory structure (k8s/dockerfiles/, k8s/helm/, k8s/scripts/)
- [ ] T002 Initialize Helm chart structure in k8s/helm/todo-app/
- [ ] T003 [P] Create Chart.yaml with metadata in k8s/helm/todo-app/Chart.yaml
- [ ] T004 [P] Create values.yaml template in k8s/helm/todo-app/values.yaml
- [ ] T005 [P] Create _helpers.tpl with template functions in k8s/helm/todo-app/templates/_helpers.tpl

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [ ] T006 Verify local Kubernetes cluster is running (minikube/kind/k3s/Docker Desktop)
- [ ] T007 Verify ingress controller is enabled in cluster
- [ ] T008 Generate namespace manifest in k8s/helm/todo-app/templates/namespace.yaml
- [ ] T009 [P] Generate secrets generation script in k8s/scripts/generate-secrets.sh
- [ ] T010 [P] Create .helmignore file in k8s/helm/todo-app/.helmignore

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Deploy Application to Local Cluster (Priority: P1) 🎯 MVP

**Goal**: Deploy frontend, backend, and database to local Kubernetes cluster with all components running and accessible

**Independent Test**: Access application at http://todo.local/ and verify CRUD operations work. All pods Running with passing health checks.

### Implementation for User Story 1

#### Dockerfiles

- [ ] T011 [P] [US1] Generate frontend Dockerfile with multi-stage build in k8s/dockerfiles/frontend.Dockerfile
- [ ] T012 [P] [US1] Generate backend Dockerfile with multi-stage build in k8s/dockerfiles/backend.Dockerfile

#### ConfigMaps and Secrets

- [ ] T013 [P] [US1] Generate frontend ConfigMap manifest in k8s/helm/todo-app/templates/configmap.yaml
- [ ] T014 [P] [US1] Generate secrets manifest with secure generation in k8s/helm/todo-app/templates/secrets.yaml

#### Database Deployment

- [ ] T015 [US1] Generate PostgreSQL PVC manifest in k8s/helm/todo-app/templates/postgres-pvc.yaml
- [ ] T016 [US1] Generate PostgreSQL StatefulSet manifest in k8s/helm/todo-app/templates/postgres-statefulset.yaml
- [ ] T017 [US1] Generate PostgreSQL Service manifest in k8s/helm/todo-app/templates/postgres-service.yaml

#### Backend Deployment

- [ ] T018 [US1] Generate backend Deployment manifest in k8s/helm/todo-app/templates/backend-deployment.yaml
- [ ] T019 [US1] Generate backend Service manifest in k8s/helm/todo-app/templates/backend-service.yaml

#### Frontend Deployment

- [ ] T020 [US1] Generate frontend Deployment manifest in k8s/helm/todo-app/templates/frontend-deployment.yaml
- [ ] T021 [US1] Generate frontend Service manifest in k8s/helm/todo-app/templates/frontend-service.yaml

#### Ingress

- [ ] T022 [US1] Generate Ingress manifest with path routing in k8s/helm/todo-app/templates/ingress.yaml

#### Build and Deploy Scripts

- [ ] T023 [P] [US1] Create image build script in k8s/scripts/build-images.sh
- [ ] T024 [P] [US1] Create image load script in k8s/scripts/load-images.sh
- [ ] T025 [US1] Create deployment script in k8s/scripts/deploy.sh
- [ ] T026 [US1] Create validation script in k8s/scripts/validate.sh

#### Deployment Execution

- [ ] T027 [US1] Build frontend and backend Docker images
- [ ] T028 [US1] Load images to local cluster registry
- [ ] T029 [US1] Install Helm release to todo-app namespace
- [ ] T030 [US1] Wait for all pods to reach Running state
- [ ] T031 [US1] Verify ingress routes configured correctly
- [ ] T032 [US1] Configure /etc/hosts entry for todo.local
- [ ] T033 [US1] Test application CRUD operations via HTTP

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - Manage Configuration Externally (Priority: P2)

**Goal**: Enable configuration changes without rebuilding container images

**Independent Test**: Modify ConfigMap values, restart pods, verify application picks up new configuration without image rebuild.

### Implementation for User Story 2

- [ ] T034 [P] [US2] Update values.yaml with parameterized configuration in k8s/helm/todo-app/values.yaml
- [ ] T035 [P] [US2] Add configuration override examples to values.yaml
- [ ] T036 [US2] Update ConfigMap template to use Helm values in k8s/helm/todo-app/templates/configmap.yaml
- [ ] T037 [US2] Update Secrets template to use Helm lookup function in k8s/helm/todo-app/templates/secrets.yaml
- [ ] T038 [US2] Create custom values file example in k8s/helm/custom-values.yaml
- [ ] T039 [US2] Test configuration update without image rebuild
- [ ] T040 [US2] Verify secrets are not exposed in logs or kubectl describe

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - Validate Deployment Health (Priority: P3)

**Goal**: Automated health validation and failure detection

**Independent Test**: Intentionally break a component (misconfigure database connection), verify health checks detect failure and report clearly.

### Implementation for User Story 3

- [ ] T041 [P] [US3] Create health validation script in k8s/scripts/health-check.sh
- [ ] T042 [P] [US3] Create resource monitoring script in k8s/scripts/monitor-resources.sh
- [ ] T043 [US3] Add health check endpoints to validation script
- [ ] T044 [US3] Add pod status checks to validation script
- [ ] T045 [US3] Add service endpoint checks to validation script
- [ ] T046 [US3] Add ingress routing checks to validation script
- [ ] T047 [US3] Test health validation with intentional failures
- [ ] T048 [US3] Verify automatic pod restart on liveness probe failure
- [ ] T049 [US3] Generate deployment health report

**Checkpoint**: All user stories should now be independently functional

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [ ] T050 [P] Create rollback script in k8s/scripts/rollback.sh
- [ ] T051 [P] Create cleanup script in k8s/scripts/cleanup.sh
- [ ] T052 [P] Add Helm chart README in k8s/helm/todo-app/README.md
- [ ] T053 [P] Create deployment documentation in k8s/README.md
- [ ] T054 Validate all manifests with kubectl --dry-run
- [ ] T055 Run helm lint on chart
- [ ] T056 Test complete deployment from scratch
- [ ] T057 Test rollback procedure
- [ ] T058 Verify resource usage within constraints (<2GB memory, <2 CPU)
- [ ] T059 Run quickstart.md validation end-to-end

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User stories can then proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2 → P3)
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) - Builds on US1 but independently testable
- **User Story 3 (P3)**: Can start after Foundational (Phase 2) - Validates US1/US2 but independently testable

### Within Each User Story

- Dockerfiles before image building
- ConfigMaps/Secrets before deployments
- Database before backend (backend depends on database)
- Backend before frontend (frontend calls backend API)
- Services after deployments
- Ingress after services
- Scripts can be created in parallel
- Deployment execution is sequential

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel
- All Foundational tasks marked [P] can run in parallel (within Phase 2)
- Once Foundational phase completes, all user stories can start in parallel (if team capacity allows)
- Dockerfiles for frontend and backend can be created in parallel
- ConfigMaps and Secrets can be created in parallel
- Scripts can be created in parallel
- Different user stories can be worked on in parallel by different team members

---

## Parallel Example: User Story 1

```bash
# Launch Dockerfile generation in parallel:
Task: "Generate frontend Dockerfile with multi-stage build in k8s/dockerfiles/frontend.Dockerfile"
Task: "Generate backend Dockerfile with multi-stage build in k8s/dockerfiles/backend.Dockerfile"

# Launch ConfigMap and Secrets generation in parallel:
Task: "Generate frontend ConfigMap manifest in k8s/helm/todo-app/templates/configmap.yaml"
Task: "Generate secrets manifest with secure generation in k8s/helm/todo-app/templates/secrets.yaml"

# Launch script creation in parallel:
Task: "Create image build script in k8s/scripts/build-images.sh"
Task: "Create image load script in k8s/scripts/load-images.sh"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test deployment end-to-end
5. Deploy/demo if ready

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together
2. Once Foundational is done:
   - Developer A: User Story 1 (deployment)
   - Developer B: User Story 2 (configuration)
   - Developer C: User Story 3 (health validation)
3. Stories complete and integrate independently

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Avoid: vague tasks, same file conflicts, cross-story dependencies that break independence
- All manifests must pass kubectl --dry-run validation
- All images must be loaded to cluster before deployment
- Helm chart must pass helm lint before install
- Follow quickstart.md for deployment validation
