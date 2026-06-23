#!/bin/bash

# 🚀 Master Service Management Tool
# One command to rule them all!

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
    echo ""
    echo "🚀 Self-Hosted Services Management Tool"
    echo "=================================================="
    echo ""
    echo "Usage: ./scripts/services.sh [COMMAND]"
    echo ""
    echo "📊 OVERVIEW COMMANDS:"
    echo "  status, st      - Show live status of all services"
    echo "  dashboard, dash - Generate HTML dashboard"
    echo "  list, ls        - Quick list of all services"
    echo ""
    echo "🔧 MANAGEMENT COMMANDS:"
    echo "  add NAME IMAGE PORT - Add new SSL service"
    echo "  logs SERVICE_NAME   - View service logs"
    echo "  restart SERVICE     - Restart specific service"
    echo "  deploy SERVICE      - Deploy/redeploy service"
    echo ""
    echo "🌐 QUICK ACCESS:"
    echo "  urls           - Show all service URLs"
    echo "  ssl            - List SSL-enabled services"
    echo "  ports          - List port-based services"
    echo ""
    echo "🎯 EXAMPLES:"
    echo "  ./scripts/services.sh status"
    echo "  ./scripts/services.sh add grafana grafana/grafana:latest 3000"
    echo "  ./scripts/services.sh logs ghost"
    echo "  ./scripts/services.sh dashboard"
    echo ""
}

quick_urls() {
    echo "🌐 Quick Service URLs:"
    echo "=================================================="
    echo ""
    echo "🔒 SSL Services (https://service.sudosallie.com):"
    echo "  📲 ntfy:  https://ntfy.sudosallie.com"
    echo "  📝 ghost: https://ghost.sudosallie.com"
    echo ""
    echo "📡 Port Services (http://192.0.2.60:PORT):"
    echo "  🏠 heimdall:    http://192.0.2.60:8090"
    echo "  🐳 portainer:   http://192.0.2.60:9000"
    echo "  📊 uptime-kuma: http://192.0.2.60:3001"
    echo "  🔄 n8n:         http://192.0.2.60:5678"
    echo "  ☁️ nextcloud:   http://192.0.2.60:8083"
    echo "  📝 wordpress:   http://192.0.2.60:8082"
    echo "  🛡️ pihole:      http://192.0.2.60:8084"
    echo "  🔒 wireguard:   http://192.0.2.60:8085"
    echo "  📈 netdata:     http://192.0.2.60:19999"
    echo "  🔀 traefik:     http://192.0.2.60:8180"
    echo ""
}

ssl_services() {
    echo "🔒 SSL-Enabled Services:"
    echo "=================================================="
    echo "  📲 ntfy Push Notifications"
    echo "     URL: https://ntfy.sudosallie.com"
    echo "     Features: Mobile push, webhooks, priorities"
    echo ""
    echo "  📝 Ghost Blog Platform"
    echo "     URL: https://ghost.sudosallie.com"
    echo "     Admin: https://ghost.sudosallie.com/ghost"
    echo "     Features: Modern blogging, newsletter, SEO"
    echo ""
    echo "✨ All SSL services use automatic Let's Encrypt certificates!"
    echo ""
}

port_services() {
    echo "📡 Port-Based Services:"
    echo "=================================================="
    echo "🏠 Heimdall Dashboard        - Port 8090 - Main homepage"
    echo "🐳 Portainer Docker          - Port 9000 - Container management"
    echo "📊 Uptime Kuma              - Port 3001 - Service monitoring"
    echo "🔄 n8n Automation           - Port 5678 - Workflow automation"
    echo "☁️ NextCloud Storage         - Port 8083 - File sync & share"
    echo "📝 WordPress CMS             - Port 8082 - Website & blog"
    echo "🛡️ Pi-hole Ad Blocker        - Port 8084 - Network DNS"
    echo "🔒 WireGuard VPN             - Port 8085 - Secure access"
    echo "📈 Netdata Monitoring        - Port 19999 - System metrics"
    echo "🔀 Traefik Proxy             - Port 8180 - SSL termination"
    echo ""
}

service_logs() {
    local service="$1"
    if [ -z "$service" ]; then
        echo "❌ Please specify service name"
        echo "Example: ./scripts/services.sh logs ghost"
        return 1
    fi
    
    echo "📋 Showing logs for: $service"
    echo "=================================================="
    ansible new -m shell -a "docker logs $service --tail 50 -f" || {
        echo "❌ Service '$service' not found or not accessible"
        echo "💡 Try: ./scripts/services.sh list"
    }
}

restart_service() {
    local service="$1"
    if [ -z "$service" ]; then
        echo "❌ Please specify service name"
        echo "Example: ./scripts/services.sh restart ghost"
        return 1
    fi
    
    echo "🔄 Restarting service: $service"
    echo "=================================================="
    ansible new -m shell -a "docker restart $service" || {
        echo "❌ Failed to restart '$service'"
        echo "💡 Check if service exists: docker ps"
    }
}

deploy_service() {
    local service="$1"
    if [ -z "$service" ]; then
        echo "❌ Please specify service name"
        echo "Example: ./scripts/services.sh deploy ghost"
        return 1
    fi
    
    if [ -f "playbooks/setup-$service.yml" ]; then
        echo "🚀 Deploying service: $service"
        echo "=================================================="
        ansible-playbook "playbooks/setup-$service.yml" -l new
    else
        echo "❌ Playbook not found: playbooks/setup-$service.yml"
        echo "💡 Available playbooks:"
        ls playbooks/setup-*.yml 2>/dev/null | sed 's/playbooks\/setup-/  /' | sed 's/\.yml//'
    fi
}

quick_list() {
    echo "📋 Service Quick List:"
    echo "=================================================="
    echo "SSL Services: ntfy, ghost"
    echo "Port Services: heimdall, portainer, uptime-kuma, n8n,"
    echo "               nextcloud, wordpress, pihole, wireguard,"
    echo "               netdata, traefik"
    echo ""
    echo "💡 Use 'status' for detailed information"
    echo "💡 Use 'urls' for quick access links"
    echo ""
}

# Main command processing
case "${1:-help}" in
    "status"|"st")
        echo "🔍 Running full status check..."
        "$SCRIPT_DIR/status-check.sh"
        ;;
    "dashboard"|"dash")
        echo "📊 Generating HTML dashboard..."
        "$SCRIPT_DIR/generate-dashboard.sh"
        ;;
    "add")
        if [ $# -lt 4 ]; then
            echo "❌ Usage: ./scripts/services.sh add NAME IMAGE PORT"
            echo "Example: ./scripts/services.sh add grafana grafana/grafana:latest 3000"
            exit 1
        fi
        "$SCRIPT_DIR/add-ssl-service.sh" "$2" "$3" "$4"
        ;;
    "logs")
        service_logs "$2"
        ;;
    "restart")
        restart_service "$2"
        ;;
    "deploy")
        deploy_service "$2"
        ;;
    "urls")
        quick_urls
        ;;
    "ssl")
        ssl_services
        ;;
    "ports")
        port_services
        ;;
    "list"|"ls")
        quick_list
        ;;
    "help"|"-h"|"--help"|"")
        show_help
        ;;
    *)
        echo "❌ Unknown command: $1"
        show_help
        exit 1
        ;;
esac 
