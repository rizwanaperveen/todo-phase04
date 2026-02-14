#!/bin/bash
# Monitor resource usage for Todo application
# Shows CPU, memory, and storage usage for all components

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Todo Application Resource Monitoring${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

NAMESPACE="todo-app"

# Check if metrics-server is available
if ! kubectl top nodes &> /dev/null; then
    echo -e "${YELLOW}⚠${NC} Metrics server not available. Resource usage data unavailable."
    echo -e "To enable metrics: ${BLUE}kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml${NC}"
    echo ""
fi

# Show node resources
echo -e "${YELLOW}Node Resources:${NC}"
kubectl top nodes 2>/dev/null || echo "Metrics not available"
echo ""

# Show pod resources
echo -e "${YELLOW}Pod Resources in $NAMESPACE:${NC}"
kubectl top pods -n "$NAMESPACE" 2>/dev/null || echo "Metrics not available"
echo ""

# Show pod resource requests and limits
echo -e "${YELLOW}Pod Resource Requests and Limits:${NC}"
kubectl get pods -n "$NAMESPACE" -o custom-columns=\
NAME:.metadata.name,\
CPU_REQ:.spec.containers[*].resources.requests.cpu,\
CPU_LIM:.spec.containers[*].resources.limits.cpu,\
MEM_REQ:.spec.containers[*].resources.requests.memory,\
MEM_LIM:.spec.containers[*].resources.limits.memory
echo ""

# Show PVC usage
echo -e "${YELLOW}Persistent Volume Claims:${NC}"
kubectl get pvc -n "$NAMESPACE"
echo ""

# Show detailed pod status
echo -e "${YELLOW}Pod Status Details:${NC}"
kubectl get pods -n "$NAMESPACE" -o wide
echo ""

# Show events (last 10)
echo -e "${YELLOW}Recent Events:${NC}"
kubectl get events -n "$NAMESPACE" --sort-by='.lastTimestamp' | tail -n 10
echo ""

# Resource summary
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Resource Summary${NC}"
echo -e "${BLUE}========================================${NC}"

# Calculate total resource requests
TOTAL_CPU_REQ=$(kubectl get pods -n "$NAMESPACE" -o json | jq -r '.items[].spec.containers[].resources.requests.cpu' | sed 's/m//' | awk '{sum+=$1} END {print sum}')
TOTAL_MEM_REQ=$(kubectl get pods -n "$NAMESPACE" -o json | jq -r '.items[].spec.containers[].resources.requests.memory' | sed 's/Mi//' | awk '{sum+=$1} END {print sum}')

echo -e "Total CPU Requests: ${GREEN}${TOTAL_CPU_REQ}m${NC}"
echo -e "Total Memory Requests: ${GREEN}${TOTAL_MEM_REQ}Mi${NC}"
echo ""

# Check if within budget
if [ "$TOTAL_CPU_REQ" -lt 2000 ] && [ "$TOTAL_MEM_REQ" -lt 2048 ]; then
    echo -e "${GREEN}✓${NC} Resource usage within budget (<2 CPU, <2GB memory)"
else
    echo -e "${YELLOW}⚠${NC} Resource usage exceeds recommended budget"
fi
