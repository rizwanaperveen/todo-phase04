#!/bin/bash
# Generate secrets for Todo application deployment
# This script generates secure random secrets for PostgreSQL and backend JWT

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Generating secrets for Todo application...${NC}"

# Generate PostgreSQL password (24 characters)
POSTGRES_PASSWORD=$(openssl rand -base64 24 | tr -d "=+/" | cut -c1-24)
echo -e "${GREEN}✓${NC} Generated PostgreSQL password"

# Generate JWT secret (32 characters)
JWT_SECRET=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-32)
echo -e "${GREEN}✓${NC} Generated JWT secret"

# Base64 encode for Kubernetes secrets
POSTGRES_PASSWORD_B64=$(echo -n "$POSTGRES_PASSWORD" | base64)
JWT_SECRET_B64=$(echo -n "$JWT_SECRET" | base64)

# Output secrets in Kubernetes format
echo ""
echo -e "${YELLOW}Generated secrets (base64 encoded):${NC}"
echo "POSTGRES_PASSWORD: $POSTGRES_PASSWORD_B64"
echo "JWT_SECRET: $JWT_SECRET_B64"

# Create secrets YAML file
SECRETS_FILE="k8s/helm/todo-app/templates/secrets.yaml"
cat > "$SECRETS_FILE" <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: postgres-secret
  namespace: {{ .Values.global.namespace }}
  labels:
    {{- include "todo-app.labels" . | nindent 4 }}
type: Opaque
data:
  POSTGRES_PASSWORD: {{ include "todo-app.postgresPassword" . }}
  POSTGRES_USER: {{ .Values.postgres.user | b64enc | quote }}
  POSTGRES_DB: {{ .Values.postgres.database | b64enc | quote }}
---
apiVersion: v1
kind: Secret
metadata:
  name: backend-secret
  namespace: {{ .Values.global.namespace }}
  labels:
    {{- include "todo-app.labels" . | nindent 4 }}
type: Opaque
data:
  JWT_SECRET: {{ include "todo-app.jwtSecret" . }}
  DATABASE_URL: {{ printf "postgresql://%s:$(POSTGRES_PASSWORD)@postgres-service:5432/%s" .Values.postgres.user .Values.postgres.database | b64enc | quote }}
EOF

echo ""
echo -e "${GREEN}✓${NC} Created secrets template at $SECRETS_FILE"
echo ""
echo -e "${YELLOW}Note:${NC} Secrets will be generated automatically during Helm install using template functions."
echo -e "${YELLOW}Note:${NC} Existing secrets will be preserved on upgrade (using lookup function)."
