#!/bin/bash
# Rollback Todo application to previous Helm release
# This script safely rolls back to the last working version

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Rollback Todo Application${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

RELEASE_NAME="todo-app"
NAMESPACE="todo-app"

# Check if release exists
if ! helm list -n "$NAMESPACE" | grep -q "$RELEASE_NAME"; then
    echo -e "${RED}✗${NC} Release $RELEASE_NAME not found in namespace $NAMESPACE"
    exit 1
fi

# Show release history
echo -e "${YELLOW}Release History:${NC}"
helm history "$RELEASE_NAME" -n "$NAMESPACE"
echo ""

# Get current revision
CURRENT_REVISION=$(helm list -n "$NAMESPACE" | grep "$RELEASE_NAME" | awk '{print $3}')
echo -e "Current revision: ${BLUE}$CURRENT_REVISION${NC}"

# Check if there's a previous revision to rollback to
if [ "$CURRENT_REVISION" -le 1 ]; then
    echo -e "${YELLOW}⚠${NC} No previous revision to rollback to"
    exit 0
fi

# Confirm rollback
echo ""
echo -e "${YELLOW}This will rollback to revision $(($CURRENT_REVISION - 1))${NC}"
read -p "Continue with rollback? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Rollback cancelled${NC}"
    exit 0
fi

# Perform rollback
echo -e "${YELLOW}Rolling back...${NC}"
helm rollback "$RELEASE_NAME" -n "$NAMESPACE" --wait --timeout 10m

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} Rollback completed successfully"
else
    echo -e "${RED}✗${NC} Rollback failed"
    exit 1
fi
echo ""

# Verify rollback
echo -e "${YELLOW}Verifying rollback...${NC}"
kubectl get pods -n "$NAMESPACE"
echo ""

# Show new status
echo -e "${YELLOW}Release Status:${NC}"
helm status "$RELEASE_NAME" -n "$NAMESPACE"
echo ""

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Rollback completed!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "Run health check: ${BLUE}./k8s/scripts/health-check.sh${NC}"
