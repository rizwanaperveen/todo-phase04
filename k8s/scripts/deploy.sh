#!/bin/bash
# Deploy Todo application to Kubernetes using Helm
# This script installs or upgrades the Helm release

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Deploying Todo Application${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CHART_PATH="$PROJECT_ROOT/k8s/helm/todo-app"

# Configuration
RELEASE_NAME="todo-app"
NAMESPACE="todo-app"
TIMEOUT="10m"

# Check if Helm is installed
if ! command -v helm &> /dev/null; then
    echo -e "${RED}✗${NC} Helm is not installed. Please install Helm 3+."
    exit 1
fi

# Check if kubectl is configured
if ! kubectl cluster-info &> /dev/null; then
    echo -e "${RED}✗${NC} Cannot connect to Kubernetes cluster. Please check kubectl configuration."
    exit 1
fi

echo -e "${YELLOW}Validating Helm chart...${NC}"
helm lint "$CHART_PATH"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} Helm chart validation passed"
else
    echo -e "${RED}✗${NC} Helm chart validation failed"
    exit 1
fi
echo ""

# Check if release exists
if helm list -n "$NAMESPACE" | grep -q "$RELEASE_NAME"; then
    echo -e "${YELLOW}Release exists. Upgrading...${NC}"
    helm upgrade "$RELEASE_NAME" "$CHART_PATH" \
        --namespace "$NAMESPACE" \
        --wait \
        --timeout "$TIMEOUT"
    ACTION="upgraded"
else
    echo -e "${YELLOW}Installing new release...${NC}"
    helm install "$RELEASE_NAME" "$CHART_PATH" \
        --namespace "$NAMESPACE" \
        --create-namespace \
        --wait \
        --timeout "$TIMEOUT"
    ACTION="installed"
fi

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} Release $ACTION successfully"
else
    echo -e "${RED}✗${NC} Failed to $ACTION release"
    exit 1
fi
echo ""

# Show release status
echo -e "${YELLOW}Release status:${NC}"
helm status "$RELEASE_NAME" -n "$NAMESPACE"
echo ""

# Show deployed resources
echo -e "${YELLOW}Deployed resources:${NC}"
kubectl get all -n "$NAMESPACE"
echo ""

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Deployment completed successfully!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "Next steps:"
echo -e "1. Validate deployment: ${BLUE}./k8s/scripts/validate.sh${NC}"
echo -e "2. Add to /etc/hosts: ${BLUE}127.0.0.1 todo.local${NC}"
echo -e "3. Access application: ${BLUE}http://todo.local/${NC}"
