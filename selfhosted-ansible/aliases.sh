#!/bin/bash

# 🚀 Handy Aliases for Self-Hosted Service Management
# Source this file in your .bashrc/.zshrc for instant commands

# Quick service management
alias services='./scripts/services.sh'
alias svc='./scripts/services.sh'
alias status='./scripts/services.sh status'
alias dashboard='./scripts/services.sh dashboard'
alias service-urls='./scripts/services.sh urls'

# Quick access to specific tools
alias ntfy-test='curl -d "Test notification" https://ntfy.sudosallie.com/test'
alias ghost-admin='echo "🌐 Ghost Admin: https://ghost.sudosallie.com/ghost"'
alias heimdall='echo "🏠 Dashboard: http://192.0.2.60:8090"'

# Container management shortcuts
alias docker-ps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias docker-logs='docker logs'
alias docker-restart='docker restart'

# Ansible shortcuts
alias ansible-ping='ansible all -m ping'
alias ansible-facts='ansible all -m setup'

echo "✅ Self-hosted service aliases loaded!"
echo ""
echo "🚀 Available aliases:"
echo "  services     - Main service tool"
echo "  status       - Quick status check"  
echo "  dashboard    - Generate HTML dashboard"
echo "  service-urls - Show all URLs"
echo "  ntfy-test    - Test ntfy notifications"
echo "  ghost-admin  - Ghost admin URL"
echo "  heimdall     - Main dashboard URL"
echo ""
echo "💡 Usage: Just type 'status' or 'services' from anywhere!"
echo "💡 Add to ~/.bashrc: source /path/to/selfhosted-ansible/aliases.sh" 
