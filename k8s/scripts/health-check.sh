#!/bin/bash
# Health check script for Todo application deployment
# Validates all components are healthy and functioning

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Todo Application Health Check${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

NAMESPACE="todo-app"
FAILED=0

# Function to check pod health
check_pod_health() {
    local app_label=$1
    local app_name=$2

    echo -e "${YELLOW}Checking $app_name health...${NC}"

    # Get pod name
    POD=$(kubectl get pods -n "$NAMESPACE" -l "app=$app_label" --no-headers | head -n 1 | awk '{print $1}')

    if [ -z "$POD" ]; then
        echo -e "${RED}✗${NC} No pod found for $app_name"
        return 1
    fi

    # Check pod status
    STATUS=$(kubectl get pod "$POD" -n "$NAMESPACE" --no-headers | awk '{print $3}')
    if [ "$STATUS" != "Running" ]; then
        echo -e "${RED}✗${NC} Pod is not running: $STATUS"
        return 1
    fi

    # Check ready status
    READY=$(kubectl get pod "$POD" -n "$NAMESPACE" --no-headers | awk '{print $2}')
    if [[ ! "$READY" =~ ^1/1 ]]; then
        echo -e "${RED}✗${NC} Pod is not ready: $READY"
        return 1
    fi

    # Check restart count
    RESTARTS=$(kubectl get pod "$POD" -n "$NAMESPACE" --no-headers | awk '{print $4}')
    if [ "$RESTARTS" -gt 3 ]; then
        echo -e "${YELLOW}⚠${NC} Pod has restarted $RESTARTS times"
    fi

    echo -e "${GREEN}✓${NC} $app_name is healthy (Pod: $POD, Status: $STATUS, Ready: $READY, Restarts: $RESTARTS)"
    return 0
}

# Check PostgreSQL health
if ! check_pod_health "todo-postgres" "PostgreSQL"; then
    FAILED=1
fi
echo ""

# Check Backend health
if ! check_pod_health "todo-backend" "Backend"; then
    FAILED=1
fi

# Additional backend health endpoint check
BACKEND_POD=$(kubectl get pods -n "$NAMESPACE" -l app=todo-backend --no-headers | head -n 1 | awk '{print $1}')
if [ -n "$BACKEND_POD" ]; then
    echo -e "${YELLOW}Checking backend /health endpoint...${NC}"
    HEALTH_RESPONSE=$(kubectl exec -n "$NAMESPACE" "$BACKEND_POD" -- curl -s http://localhost:8002/health 2>/dev/null || echo "failed")
    if echo "$HEALTH_RESPONSE" | grep -q "healthy"; then
        echo -e "${GREEN}✓${NC} Backend health endpoint responding correctly"
    else
        echo -e "${RED}✗${NC} Backend health endpoint check failed"
        FAILED=1
    fi
fi
echo ""

# Check Frontend health
if ! check_pod_health "todo-frontend" "Frontend"; then
    FAILED=1
fi
echo ""

# Check service endpoints
echo -e "${YELLOW}Checking service endpoints...${NC}"
for service in frontend-service backend-service postgres-service; do
    ENDPOINTS=$(kubectl get endpoints "$service" -n "$NAMESPACE" --no-headers 2>/dev/null | awk '{print $2}')
    if [ -z "$ENDPOINTS" ] || [ "$ENDPOINTS" = "<none>" ]; then
        echo -e "${RED}✗${NC} Service $service has no endpoints"
        FAILED=1
    else
        echo -e "${GREEN}✓${NC} Service $service has endpoints: $ENDPOINTS"
    fi
done
echo ""

# Check ingress
echo -e "${YELLOW}Checking ingress configuration...${NC}"
INGRESS_STATUS=$(kubectl get ingress todo-ingress -n "$NAMESPACE" --no-headers 2>/dev/null | awk '{print $4}')
if [ -n "$INGRESS_STATUS" ]; then
    echo -e "${GREEN}✓${NC} Ingress configured with address: $INGRESS_STATUS"
else
    echo -e "${YELLOW}⚠${NC} Ingress address not yet assigned"
fi
echo ""

# Summary
echo -e "${BLUE}========================================${NC}"
if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All health checks passed!${NC}"
    echo -e "${GREEN}Application is healthy and ready${NC}"
    exit 0
else
    echo -e "${RED}✗ Some health checks failed${NC}"
    echo -e "${RED}Please investigate the issues above${NC}"
    exit 1
fi
