#!/bin/bash
# Validate Todo application deployment
# This script checks all resources and health endpoints

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Validating Todo Application Deployment${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

NAMESPACE="todo-app"
FAILED=0

# Check namespace
echo -e "${YELLOW}Checking namespace...${NC}"
if kubectl get namespace "$NAMESPACE" &> /dev/null; then
    echo -e "${GREEN}✓${NC} Namespace exists: $NAMESPACE"
else
    echo -e "${RED}✗${NC} Namespace not found: $NAMESPACE"
    FAILED=1
fi
echo ""

# Check pods
echo -e "${YELLOW}Checking pods...${NC}"
PODS=$(kubectl get pods -n "$NAMESPACE" --no-headers)
if [ -z "$PODS" ]; then
    echo -e "${RED}✗${NC} No pods found"
    FAILED=1
else
    echo "$PODS"

    # Check if all pods are running
    NOT_RUNNING=$(echo "$PODS" | grep -v "Running" | grep -v "Completed" || true)
    if [ -n "$NOT_RUNNING" ]; then
        echo -e "${RED}✗${NC} Some pods are not running"
        FAILED=1
    else
        echo -e "${GREEN}✓${NC} All pods are running"
    fi
fi
echo ""

# Check services
echo -e "${YELLOW}Checking services...${NC}"
kubectl get services -n "$NAMESPACE"
echo -e "${GREEN}✓${NC} Services listed"
echo ""

# Check ingress
echo -e "${YELLOW}Checking ingress...${NC}"
kubectl get ingress -n "$NAMESPACE"
echo -e "${GREEN}✓${NC} Ingress listed"
echo ""

# Check PVC
echo -e "${YELLOW}Checking persistent volume claims...${NC}"
PVC_STATUS=$(kubectl get pvc -n "$NAMESPACE" --no-headers | awk '{print $2}')
if [ "$PVC_STATUS" = "Bound" ]; then
    echo -e "${GREEN}✓${NC} PVC is bound"
else
    echo -e "${RED}✗${NC} PVC is not bound: $PVC_STATUS"
    FAILED=1
fi
kubectl get pvc -n "$NAMESPACE"
echo ""

# Check backend health endpoint
echo -e "${YELLOW}Checking backend health endpoint...${NC}"
BACKEND_POD=$(kubectl get pods -n "$NAMESPACE" -l app=todo-backend --no-headers | head -n 1 | awk '{print $1}')
if [ -n "$BACKEND_POD" ]; then
    HEALTH_CHECK=$(kubectl exec -n "$NAMESPACE" "$BACKEND_POD" -- curl -s http://localhost:8002/health || echo "failed")
    if echo "$HEALTH_CHECK" | grep -q "healthy"; then
        echo -e "${GREEN}✓${NC} Backend health check passed"
    else
        echo -e "${RED}✗${NC} Backend health check failed"
        FAILED=1
    fi
else
    echo -e "${RED}✗${NC} Backend pod not found"
    FAILED=1
fi
echo ""

# Check frontend accessibility
echo -e "${YELLOW}Checking frontend accessibility...${NC}"
FRONTEND_POD=$(kubectl get pods -n "$NAMESPACE" -l app=todo-frontend --no-headers | head -n 1 | awk '{print $1}')
if [ -n "$FRONTEND_POD" ]; then
    FRONTEND_CHECK=$(kubectl exec -n "$NAMESPACE" "$FRONTEND_POD" -- curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/ || echo "000")
    if [ "$FRONTEND_CHECK" = "200" ]; then
        echo -e "${GREEN}✓${NC} Frontend is accessible"
    else
        echo -e "${RED}✗${NC} Frontend returned status: $FRONTEND_CHECK"
        FAILED=1
    fi
else
    echo -e "${RED}✗${NC} Frontend pod not found"
    FAILED=1
fi
echo ""

# Check database connectivity
echo -e "${YELLOW}Checking database connectivity...${NC}"
POSTGRES_POD=$(kubectl get pods -n "$NAMESPACE" -l app=todo-postgres --no-headers | head -n 1 | awk '{print $1}')
if [ -n "$POSTGRES_POD" ]; then
    DB_CHECK=$(kubectl exec -n "$NAMESPACE" "$POSTGRES_POD" -- pg_isready -U postgres || echo "failed")
    if echo "$DB_CHECK" | grep -q "accepting connections"; then
        echo -e "${GREEN}✓${NC} Database is accepting connections"
    else
        echo -e "${RED}✗${NC} Database connectivity check failed"
        FAILED=1
    fi
else
    echo -e "${RED}✗${NC} PostgreSQL pod not found"
    FAILED=1
fi
echo ""

# Summary
echo -e "${BLUE}========================================${NC}"
if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All validation checks passed!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "Application is ready to use:"
    echo -e "1. Add to /etc/hosts: ${BLUE}127.0.0.1 todo.local${NC}"
    echo -e "2. Access frontend: ${BLUE}http://todo.local/${NC}"
    echo -e "3. Access backend API: ${BLUE}http://todo.local/api/health${NC}"
    exit 0
else
    echo -e "${RED}✗ Some validation checks failed${NC}"
    echo -e "${RED}========================================${NC}"
    echo ""
    echo -e "Troubleshooting:"
    echo -e "- Check pod logs: ${BLUE}kubectl logs -n $NAMESPACE <pod-name>${NC}"
    echo -e "- Check events: ${BLUE}kubectl get events -n $NAMESPACE --sort-by='.lastTimestamp'${NC}"
    echo -e "- Describe resources: ${BLUE}kubectl describe <resource> -n $NAMESPACE${NC}"
    exit 1
fi
