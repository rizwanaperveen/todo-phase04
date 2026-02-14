#!/bin/bash
# Build Docker images for Todo application
# This script builds frontend and backend images with multi-stage builds

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Building Todo Application Docker Images${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Image tags
FRONTEND_IMAGE="todo-frontend:latest"
BACKEND_IMAGE="todo-backend:latest"

# Build frontend image
echo -e "${YELLOW}Building frontend image...${NC}"
cd "$PROJECT_ROOT/frontend"
docker build -t "$FRONTEND_IMAGE" -f "$PROJECT_ROOT/k8s/dockerfiles/frontend.Dockerfile" .
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} Frontend image built successfully: $FRONTEND_IMAGE"
else
    echo -e "${RED}✗${NC} Failed to build frontend image"
    exit 1
fi
echo ""

# Build backend image
echo -e "${YELLOW}Building backend image...${NC}"
cd "$PROJECT_ROOT/backend"
docker build -t "$BACKEND_IMAGE" -f "$PROJECT_ROOT/k8s/dockerfiles/backend.Dockerfile" .
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} Backend image built successfully: $BACKEND_IMAGE"
else
    echo -e "${RED}✗${NC} Failed to build backend image"
    exit 1
fi
echo ""

# Verify images
echo -e "${YELLOW}Verifying built images...${NC}"
docker images | grep "todo-"
echo ""

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}All images built successfully!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "Next step: Load images to cluster with ${BLUE}./k8s/scripts/load-images.sh${NC}"
