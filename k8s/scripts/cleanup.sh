#!/bin/bash
# Cleanup Todo application deployment
# This script removes all Kubernetes resources and optionally removes images

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Cleanup Todo Application${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

RELEASE_NAME="todo-app"
NAMESPACE="todo-app"

# Warning
echo -e "${RED}WARNING: This will delete all application resources!${NC}"
echo -e "This includes:"
echo -e "  - All pods and deployments"
echo -e "  - All services and ingress"
echo -e "  - All persistent data (database)"
echo -e "  - The entire namespace"
echo ""

read -p "Are you sure you want to continue? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Cleanup cancelled${NC}"
    exit 0
fi

# Uninstall Helm release
echo -e "${YELLOW}Uninstalling Helm release...${NC}"
if helm list -n "$NAMESPACE" | grep -q "$RELEASE_NAME"; then
    helm uninstall "$RELEASE_NAME" -n "$NAMESPACE"
    echo -e "${GREEN}✓${NC} Helm release uninstalled"
else
    echo -e "${YELLOW}⚠${NC} Helm release not found"
fi
echo ""

# Delete namespace
echo -e "${YELLOW}Deleting namespace...${NC}"
if kubectl get namespace "$NAMESPACE" &> /dev/null; then
    kubectl delete namespace "$NAMESPACE" --timeout=5m
    echo -e "${GREEN}✓${NC} Namespace deleted"
else
    echo -e "${YELLOW}⚠${NC} Namespace not found"
fi
echo ""

# Ask about image cleanup
echo -e "${YELLOW}Do you want to remove Docker images from the cluster?${NC}"
read -p "Remove images? (y/N): " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    # Detect cluster type
    if command -v minikube &> /dev/null && minikube status &> /dev/null; then
        echo -e "${YELLOW}Removing images from minikube...${NC}"
        minikube image rm todo-frontend:latest 2>/dev/null || true
        minikube image rm todo-backend:latest 2>/dev/null || true
        echo -e "${GREEN}✓${NC} Images removed from minikube"
    elif command -v kind &> /dev/null && kind get clusters 2>/dev/null | grep -q .; then
        CLUSTER_NAME=$(kind get clusters | head -n 1)
        echo -e "${YELLOW}Removing images from kind...${NC}"
        docker exec -it "${CLUSTER_NAME}-control-plane" crictl rmi todo-frontend:latest 2>/dev/null || true
        docker exec -it "${CLUSTER_NAME}-control-plane" crictl rmi todo-backend:latest 2>/dev/null || true
        echo -e "${GREEN}✓${NC} Images removed from kind"
    else
        echo -e "${YELLOW}⚠${NC} Automatic image removal not supported for this cluster type"
        echo -e "Remove images manually if needed"
    fi
    echo ""

    # Ask about local Docker images
    echo -e "${YELLOW}Do you want to remove local Docker images?${NC}"
    read -p "Remove local images? (y/N): " -n 1 -r
    echo ""

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        docker rmi todo-frontend:latest 2>/dev/null || true
        docker rmi todo-backend:latest 2>/dev/null || true
        echo -e "${GREEN}✓${NC} Local Docker images removed"
    fi
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Cleanup completed!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "To redeploy:"
echo -e "1. Build images: ${BLUE}./k8s/scripts/build-images.sh${NC}"
echo -e "2. Load images: ${BLUE}./k8s/scripts/load-images.sh${NC}"
echo -e "3. Deploy: ${BLUE}./k8s/scripts/deploy.sh${NC}"
