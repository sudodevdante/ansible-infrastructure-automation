#!/bin/bash

# 🔍 Smart Service Status Checker
# Scans all running services and shows their status with URLs

set -e

DOMAIN="sudosallie.com"
SERVER_IP="${SERVER_IP:-192.0.2.60}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo "🔍 Scanning Self-Hosted Services Status..."
echo "=================================================="

# Function to check service status
check_service() {
    local service_name="$1"
    local url="$2"
    local port="$3"
    local description="$4"
    
    # Check if container is running
    if ansible new -m shell -a "docker ps --format 'table {{.Names}}' | grep -q '^${service_name}$'" &>/dev/null; then
        container_status="${GREEN}✅ Running${NC}"
        
        # Check HTTP response if URL provided
        if [ ! -z "$url" ]; then
            http_code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$url" 2>/dev/null || echo "000")
            if [ "$http_code" = "200" ]; then
                web_status="${GREEN}✅ $http_code${NC}"
            elif [ "$http_code" = "307" ] || [ "$http_code" = "302" ]; then
                web_status="${YELLOW}🔄 $http_code${NC}"
            else
                web_status="${RED}❌ $http_code${NC}"
            fi
        else
            web_status="${BLUE}📡 Port $port${NC}"
        fi
    else
        container_status="${RED}❌ Stopped${NC}"
        web_status="${RED}❌ N/A${NC}"
    fi
    
    printf "%-15s %-12s %-12s %-35s %s\n" "$service_name" "$container_status" "$web_status" "$url" "$description"
}

echo ""
printf "%-15s %-12s %-12s %-35s %s\n" "SERVICE" "CONTAINER" "WEB" "URL" "DESCRIPTION"
echo "---------------------------------------------------------------------------------------------------"

# SSL-enabled services (via Traefik)
check_service "ntfy" "https://ntfy.$DOMAIN" "443" "📲 Push Notifications"
check_service "ghost" "https://ghost.$DOMAIN" "443" "📝 Blog Platform"

# Port-based services  
check_service "heimdall" "http://$SERVER_IP:8090" "8090" "🏠 App Dashboard"
check_service "portainer" "http://$SERVER_IP:9000" "9000" "🐳 Docker Management"
check_service "uptime-kuma" "http://$SERVER_IP:3001" "3001" "📊 Uptime Monitoring"
check_service "n8n" "http://$SERVER_IP:5678" "5678" "🔄 Workflow Automation"
check_service "nextcloud" "http://$SERVER_IP:8083" "8083" "☁️ File Storage"
check_service "wordpress" "http://$SERVER_IP:8082" "8082" "📝 WordPress Site"
check_service "pihole" "http://$SERVER_IP:8084" "8084" "🛡️ DNS Ad Blocker"
check_service "wireguard" "http://$SERVER_IP:8085" "8085" "🔒 VPN Server"
check_service "netdata" "http://$SERVER_IP:19999" "19999" "📈 System Monitoring"
check_service "traefik" "http://$SERVER_IP:8180" "8180" "🔀 SSL Proxy"

echo ""
echo "🌐 Network Information:"
echo "---------------------------------------------------------------------------------------------------"
echo "Server IP: $SERVER_IP"
echo "Domain: $DOMAIN"
echo "SSL Services: https://service.$DOMAIN (automatic HTTPS)"
echo "Port Services: http://$SERVER_IP:PORT (direct access)"

echo ""
echo "🎯 Quick Actions:"
echo "---------------------------------------------------------------------------------------------------"
echo "• Full Status: ./scripts/status-check.sh"
echo "• Add Service: ./scripts/add-ssl-service.sh NAME IMAGE PORT"
echo "• View Logs: docker logs SERVICE_NAME"
echo "• Dashboard: http://$SERVER_IP:8090 (Heimdall)"

# Check system resources
echo ""
echo "💻 System Resources:"
echo "---------------------------------------------------------------------------------------------------"
if command -v ansible &> /dev/null; then
    ansible new -m shell -a "df -h / | tail -1 | awk '{print \"Disk Usage: \" \$3 \"/\" \$2 \" (\" \$5 \" used)\"}'" 2>/dev/null || echo "Disk: Unable to check"
    ansible new -m shell -a "free -h | grep Mem | awk '{print \"Memory: \" \$3 \"/\" \$2 \" (\" int(\$3/\$2*100) \"% used)\"}'" 2>/dev/null || echo "Memory: Unable to check"
    ansible new -m shell -a "uptime | awk -F'load average:' '{print \"Load Average:\" \$2}'" 2>/dev/null || echo "Load: Unable to check"
fi

echo ""
echo "✨ Status check completed! Use this script anytime with: ./scripts/status-check.sh" 
