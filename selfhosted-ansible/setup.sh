#!/bin/bash

# Selfhosted Ansible Setup Script
# This script helps you quickly set up and run the selfhosted Ansible project

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Ansible is installed
check_ansible() {
    if ! command -v ansible &> /dev/null; then
        print_error "Ansible is not installed. Please install it first:"
        echo "  pip install ansible"
        exit 1
    fi
    print_success "Ansible is installed"
}

# Install required collections
install_collections() {
    print_status "Installing required Ansible collections..."
    if ansible-galaxy install -r requirements.yml; then
        print_success "Ansible collections installed"
    else
        print_warning "Failed to install some collections, but continuing..."
    fi
}

# Check syntax of all playbooks
check_syntax() {
    print_status "Checking syntax of all playbooks..."
    if ansible-playbook --syntax-check playbooks/*.yml; then
        print_success "All playbooks have valid syntax"
    else
        print_error "Syntax errors found in playbooks"
        exit 1
    fi
}

# Test connectivity to servers
test_connectivity() {
    print_status "Testing connectivity to servers..."
    if ansible servers -m ping; then
        print_success "Successfully connected to all servers"
    else
        print_warning "Some servers are not reachable. Please check your inventory and SSH configuration."
    fi
}

# Display menu
show_menu() {
    echo
    echo "=== Selfhosted Ansible Setup ==="
    echo
    echo "Available playbooks:"
    echo "1) Nginx Proxy Manager (Reverse proxy with SSL management)"
    echo "2) Netdata (System monitoring)"
    echo "3) Traefik (Modern reverse proxy)"
    echo "4) WordPress (CMS with MySQL)"
    echo "5) NextCloud (File storage and collaboration)"
    echo "6) Pi-hole (DNS sinkhole and ad blocker)"
    echo "7) WireGuard (VPN server with web management)"
    echo "8) Run all services"
    echo "9) Test connectivity only"
    echo "10) Check syntax only"
    echo "q) Quit"
    echo
}

# Run specific playbook
run_playbook() {
    local playbook=$1
    local description=$2
    
    print_status "Running $description..."
    if ansible-playbook "playbooks/$playbook"; then
        print_success "$description completed successfully"
    else
        print_error "$description failed"
        return 1
    fi
}

# Main execution
main() {
    echo "=== Selfhosted Ansible Setup Script ==="
    echo
    
    # Perform initial checks
    check_ansible
    install_collections
    check_syntax
    
    # Interactive menu
    while true; do
        show_menu
        read -p "Choose an option [1-10/q]: " choice
        
        case $choice in
            1)
                run_playbook "setup-nginx-proxy-manager.yml" "Nginx Proxy Manager"
                ;;
            2)
                run_playbook "setup-netdata.yml" "Netdata"
                ;;
            3)
                run_playbook "setup-traefik.yml" "Traefik"
                ;;
            4)
                run_playbook "setup-wordpress.yml" "WordPress"
                ;;
            5)
                run_playbook "setup-nextcloud.yml" "NextCloud"
                ;;
            6)
                run_playbook "setup-pihole.yml" "Pi-hole"
                ;;
            7)
                run_playbook "setup-wireguard.yml" "WireGuard VPN"
                ;;
            8)
                print_status "Running all playbooks..."
                run_playbook "setup-nginx-proxy-manager.yml" "Nginx Proxy Manager" || continue
                run_playbook "setup-netdata.yml" "Netdata" || continue
                run_playbook "setup-traefik.yml" "Traefik" || continue
                run_playbook "setup-wordpress.yml" "WordPress" || continue
                run_playbook "setup-nextcloud.yml" "NextCloud" || continue
                run_playbook "setup-pihole.yml" "Pi-hole" || continue
                run_playbook "setup-wireguard.yml" "WireGuard VPN" || continue
                print_success "All services deployed successfully!"
                ;;
            9)
                test_connectivity
                ;;
            10)
                check_syntax
                ;;
            q|Q)
                print_status "Goodbye!"
                exit 0
                ;;
            *)
                print_warning "Invalid option. Please choose 1-10 or q."
                ;;
        esac
        
        echo
        read -p "Press Enter to continue..."
    done
}

# Run main function
main "$@" 