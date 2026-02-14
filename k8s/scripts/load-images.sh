#!/bin/bash
# Load Docker images to local Kubernetes cluster
# Supports minikube, kind, k3s, and Docker Desktop

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Loading Images to Kubernetes Cluster${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Image tags
FRONTEND_IMAGE="todo-frontend:latest"
BACKEND_IMAGE="todo-backend:latest"

# Detect cluster type
detect_cluster() {
    if command -v minikube &> /dev/null && minikube status &> /dev/null; then
        echo "minikube"
    elif command -v kind &> /dev/null && kind get clusters 2>/dev/null | grep -q .; then
        echo "kind"
    elif command -v k3s &> /dev/null; then
        echo "k3s"
    elif kubectl config current-context | grep -q "docker-desktop"; then
        echo "docker-desktop"
    else
        echo "unknown"
    fi
}

CLUSTER_TYPE=$(detect_cluster)
echo -e "${YELLOW}Detected cluster type: ${CLUSTER_TYPE}${NC}"
echo ""

# Load images based on cluster type
case $CLUSTER_TYPE in
    minikube)
        echo -e "${YELLOW}Loading images to minikube...${NC}"
        minikube image load "$FRONTEND_IMAGE"
        minikube image load "$BACKEND_IMAGE"
        echo -e "${GREEN}✓${NC} Images loaded to minikube"
        ;;

    kind)
        echo -e "${YELLOW}Loading images to kind...${NC}"
        CLUSTER_NAME=$(kind get clusters | head -n 1)
        kind load docker-image "$FRONTEND_IMAGE" --name "$CLUSTER_NAME"
        kind load docker-image "$BACKEND_IMAGE" --name "$CLUSTER_NAME"
        echo -e "${GREEN}✓${NC} Images loaded to kind cluster: $CLUSTER_NAME"
        ;;

    k3s)
        echo -e "${YELLOW}Loading images to k3s...${NC}"
        docker save "$FRONTEND_IMAGE" | sudo k3s ctr images import -
        docker save "$BACKEND_IMAGE" | sudo k3s ctr images import -
        echo -e "${GREEN}✓${NC} Images loaded to k3s"
        ;;

    docker-desktop)
        echo -e "${GREEN}✓${NC} Docker Desktop uses local Docker daemon - images already available"
        ;;

    *)
        echo -e "${RED}✗${NC} Unknown cluster type. Please load images manually."
        echo -e "Supported clusters: minikube, kind, k3s, docker-desktop"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Images loaded successfully!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "Next step: Deploy with ${BLUE}./k8s/scripts/deploy.sh${NC}"
