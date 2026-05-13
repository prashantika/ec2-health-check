#!/bin/bash

##############################################################################
# EC2 Instance Health Check Script
# 
# This script analyzes the health of an EC2 instance based on:
# - CPU utilization
# - Memory usage
# - Disk space usage
#
# Health Status:
# - HEALTHY: All metrics are below 60%
# - UNHEALTHY: Any metric is 60% or above
#
# Usage:
#   ./ec2-health-check.sh              # Basic health status
#   ./ec2-health-check.sh explain      # Health status with detailed explanation
#
##############################################################################

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Thresholds
THRESHOLD=60

##############################################################################
# Function: Get CPU utilization
# Returns: CPU usage percentage (0-100)
##############################################################################
get_cpu_usage() {
    # Get average CPU utilization over the last 1 minute
    # Using top command with batch mode for a single iteration
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d'.' -f1)
    echo "$cpu_usage"
}

##############################################################################
# Function: Get Memory utilization
# Returns: Memory usage percentage (0-100)
##############################################################################
get_memory_usage() {
    # Get memory usage percentage using free command
    local mem_usage=$(free | grep Mem | awk '{printf("%.0f", ($3/$2) * 100)}')
    echo "$mem_usage"
}

##############################################################################
# Function: Get Disk Space utilization
# Returns: Disk usage percentage (0-100)
##############################################################################
get_disk_usage() {
    # Get disk usage percentage for root partition
    # Using df command with percentage output
    local disk_usage=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
    echo "$disk_usage"
}

##############################################################################
# Function: Determine health status based on metrics
# Arguments: cpu_usage, memory_usage, disk_usage
# Returns: "HEALTHY" or "UNHEALTHY"
##############################################################################
determine_health_status() {
    local cpu=$1
    local memory=$2
    local disk=$3
    
    if [[ $cpu -ge $THRESHOLD ]] || [[ $memory -ge $THRESHOLD ]] || [[ $disk -ge $THRESHOLD ]]; then
        echo "UNHEALTHY"
    else
        echo "HEALTHY"
    fi
}

##############################################################################
# Function: Print health status
##############################################################################
print_health_status() {
    local status=$1
    local cpu=$2
    local memory=$3
    local disk=$4
    
    if [[ "$status" == "HEALTHY" ]]; then
        echo -e "${GREEN}[✓] HEALTH STATUS: HEALTHY${NC}"
    else
        echo -e "${RED}[✗] HEALTH STATUS: UNHEALTHY${NC}"
    fi
    
    echo ""
    echo "Resource Utilization:"
    echo "  CPU Usage:     ${cpu}%"
    echo "  Memory Usage:  ${memory}%"
    echo "  Disk Usage:    ${disk}%"
}

##############################################################################
# Function: Print detailed explanation
##############################################################################
print_explanation() {
    local status=$1
    local cpu=$2
    local memory=$3
    local disk=$4
    
    echo ""
    echo "================================"
    echo "DETAILED ANALYSIS"
    echo "================================"
    echo ""
    
    # CPU explanation
    echo -n "CPU Usage (${cpu}%): "
    if [[ $cpu -ge $THRESHOLD ]]; then
        echo -e "${RED}[WARNING]${NC}"
        echo "  → CPU utilization is at or above the threshold of ${THRESHOLD}%"
        echo "  → This indicates high CPU load on the instance"
        echo "  → Possible causes: CPU-intensive processes, insufficient resources"
        echo "  → Recommendation: Monitor running processes, consider scaling up"
    else
        echo -e "${GREEN}[OK]${NC}"
        echo "  → CPU utilization is below the threshold of ${THRESHOLD}%"
        echo "  → CPU performance is within acceptable limits"
    fi
    echo ""
    
    # Memory explanation
    echo -n "Memory Usage (${memory}%): "
    if [[ $memory -ge $THRESHOLD ]]; then
        echo -e "${RED}[WARNING]${NC}"
        echo "  → Memory utilization is at or above the threshold of ${THRESHOLD}%"
        echo "  → This indicates high memory consumption on the instance"
        echo "  → Possible causes: Memory leaks, too many processes, insufficient RAM"
        echo "  → Recommendation: Review running services, increase instance memory"
    else
        echo -e "${GREEN}[OK]${NC}"
        echo "  → Memory utilization is below the threshold of ${THRESHOLD}%"
        echo "  → Memory performance is within acceptable limits"
    fi
    echo ""
    
    # Disk explanation
    echo -n "Disk Usage (${disk}%): "
    if [[ $disk -ge $THRESHOLD ]]; then
        echo -e "${RED}[WARNING]${NC}"
        echo "  → Disk utilization is at or above the threshold of ${THRESHOLD}%"
        echo "  → This indicates limited disk space available on the instance"
        echo "  → Possible causes: Large log files, accumulated data, insufficient storage"
        echo "  → Recommendation: Clean up logs, old files, or extend volume size"
    else
        echo -e "${GREEN}[OK]${NC}"
        echo "  → Disk utilization is below the threshold of ${THRESHOLD}%"
        echo "  → Disk performance is within acceptable limits"
    fi
    echo ""
    
    # Overall summary
    echo "================================"
    echo "OVERALL RECOMMENDATION"
    echo "================================"
    if [[ "$status" == "HEALTHY" ]]; then
        echo -e "${GREEN}The instance is operating normally with good resource availability.${NC}"
        echo "No immediate action is required."
    else
        echo -e "${RED}The instance has resource constraints that may impact performance.${NC}"
        echo "Review the warnings above and take appropriate action."
    fi
}

##############################################################################
# Main Script Execution
##############################################################################

# Check if explain argument was provided
EXPLAIN=false
if [[ $# -gt 0 ]]; then
    if [[ "$1" == "explain" ]]; then
        EXPLAIN=true
    else
        echo "Usage: $0 [explain]"
        echo ""
        echo "Options:"
        echo "  explain    Show detailed explanation of health status"
        exit 1
    fi
fi

# Collect metrics
echo "Analyzing EC2 instance health..."
echo ""

CPU=$(get_cpu_usage)
MEMORY=$(get_memory_usage)
DISK=$(get_disk_usage)

# Determine health status
STATUS=$(determine_health_status "$CPU" "$MEMORY" "$DISK")

# Print health status
print_health_status "$STATUS" "$CPU" "$MEMORY" "$DISK"

# Print explanation if requested
if [[ "$EXPLAIN" == true ]]; then
    print_explanation "$STATUS" "$CPU" "$MEMORY" "$DISK"
fi

echo ""

# Exit with appropriate code
if [[ "$STATUS" == "HEALTHY" ]]; then
    exit 0
else
    exit 1
fi
