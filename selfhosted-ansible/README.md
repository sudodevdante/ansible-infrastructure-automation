# Selfhosted Ansible Setup

Automated provisioning of self-hosted applications using Ansible and Docker with enhanced security and reliability.

## 🎯 Status Update - BULLETPROOF SSL DEPLOYMENT

### ✅ **ALL ISSUES FIXED - PRODUCTION READY**

**🔒 SSL now works automatically for every service.**

**Implemented fixes:**
- ✅ **Automatic network creation** and connection
- ✅ **Service discovery** via `traefik.docker.network=traefik`  
- ✅ **ACME certificate** storage fix
- ✅ **HTTP → HTTPS** automatic redirects
- ✅ **Mobile push notifications** enabled

### 🚀 **1-Command SSL Service Deployment:**

```bash
# Generate ANY service with automatic SSL:
./scripts/add-ssl-service.sh SERVICE_NAME IMAGE:TAG PORT

# Deploy with perfect HTTPS:
ansible-playbook playbooks/setup-SERVICE_NAME.yml -l new

# Add DNS → DONE! ✅
```

**Result**: `https://service.sudosallie.com` works immediately!

---

## 📊 **SMART SERVICE OVERVIEW - NEVER LOSE TRACK!**

### 🔍 **Instant Status Checking:**

```bash
# Quick overview of all services:
./scripts/services.sh urls

# Full status with health checks:
./scripts/services.sh status

# Beautiful HTML dashboard:
./scripts/services.sh dashboard
```

### 🚀 **One Command Service Management:**

```bash
# View service logs:
./scripts/services.sh logs ghost

# Restart a service:
./scripts/services.sh restart ntfy

# Add new service with SSL:
./scripts/services.sh add grafana grafana/grafana:latest 3000
```

### ⚡ **Super Quick Aliases:**

```bash
# Load handy shortcuts:
source aliases.sh

# Then use instant commands:
status           # Show all service status
dashboard        # Generate HTML overview
service-urls     # Quick URL list
ntfy-test        # Test notification
```

**Never forget a URL or port again!** 🎯

---

## Features

- **Secure Docker Installation**: Uses official Docker CE with proper security configurations
- **Port Management**: Configurable ports to prevent service conflicts
- **Idempotent Deployments**: Uses proper Ansible modules for reliable infrastructure management
- **Enhanced Security**: Removed insecure Docker TCP exposure, added proper authentication
- **Service Isolation**: Each service runs in isolated Docker containers with proper networking

## Prerequisites

Before running these playbooks, ensure you have:

1. **Ansible installed** on your control machine:
   ```bash
   pip install ansible
   ```

2. **Install required collections**:
   ```bash
   ansible-galaxy install -r requirements.yml
   ```

3. **Target servers** running Ubuntu/Debian with SSH access

## Quick Start

### Option 1: Using the Setup Script (Recommended)

```bash
./setup.sh
```

The interactive script will guide you through the setup process and help you deploy services.

### Option 2: Manual Setup

1. **Configure your inventory**:
   Edit `inventory/hosts.ini` with your server details:
   ```ini
   [servers]
   myserver ansible_host=YOUR_SERVER_IP ansible_user=root
   
   [docker_hosts]
   myserver
   ```

2. **Install requirements**:
   ```bash
   ansible-galaxy install -r requirements.yml
   ```

3. **Customize variables** (optional):
   Edit `inventory/group_vars/all.yml` to adjust ports and settings

4. **Run a playbook**:
   ```bash
   ansible-playbook playbooks/setup-nginx-proxy-manager.yml
   ```

## Available Playbooks

### Nginx Proxy Manager
Reverse proxy with SSL/TLS management and web interface.

```bash
ansible-playbook playbooks/setup-nginx-proxy-manager.yml
```

**Access**: http://YOUR_SERVER:8181 (admin interface)
- Default login: admin@example.com / changeme

### Netdata
Real-time system monitoring and performance analytics.

```bash
ansible-playbook playbooks/setup-netdata.yml
```

**Access**: http://YOUR_SERVER:19999

### Traefik
Modern reverse proxy with automatic SSL certificates.

```bash
ansible-playbook playbooks/setup-traefik.yml
```

**Access**: 
- Dashboard: http://YOUR_SERVER:8180
- HTTP: http://YOUR_SERVER:8080
- HTTPS: http://YOUR_SERVER:8443

### WordPress
Complete WordPress installation with MySQL database.

```bash
ansible-playbook playbooks/setup-wordpress.yml
```

**Access**: http://YOUR_SERVER:8082

### NextCloud
Self-hosted file storage and collaboration platform with PostgreSQL and Redis.

```bash
ansible-playbook playbooks/setup-nextcloud.yml
```

**Access**: http://YOUR_SERVER:8083
- Default admin: admin / admin_secure_password (⚠️ Change immediately!)

### Pi-hole
Network-wide ad blocking and DNS sinkhole with web management interface.

```bash
ansible-playbook playbooks/setup-pihole.yml
```

**Access**: 
- Web Interface: http://YOUR_SERVER:8084/admin
- DNS Server: YOUR_SERVER:5353
- Default admin password: pihole_secure_password (⚠️ Change immediately!)

### WireGuard VPN
Modern VPN server with web-based client management and QR codes.

```bash
ansible-playbook playbooks/setup-wireguard.yml
```

**Access**: 
- Web Interface: http://YOUR_SERVER:8085
- VPN Server: YOUR_SERVER:51820/udp
- Default admin password: wireguard_admin_password (⚠️ Change immediately!)
- Features: Mobile QR codes, traffic stats, Pi-hole DNS integration

### n8n Workflow Automation
Powerful workflow automation platform for connecting apps and services.

```bash
ansible-playbook playbooks/setup-n8n.yml
```

**Access**: http://YOUR_SERVER:5678
- Default admin: admin / n8n_admin_password (⚠️ Change immediately!)
- Features: Visual workflow editor, 600+ integrations, webhook support, scheduling

### Portainer Docker Management
Web-based Docker container management platform for easy administration.

```bash
ansible-playbook playbooks/setup-portainer.yml
```

**Access**: http://YOUR_SERVER:9000
- First-time setup: Create admin account on first visit
- Features: Container management, stack deployment, resource monitoring, Docker Hub integration

### Uptime Kuma Monitoring
Beautiful uptime monitoring and status page platform for all your services.

```bash
ansible-playbook playbooks/setup-uptime-kuma.yml
```

**Access**: http://YOUR_SERVER:3001
- First-time setup: Create admin account on first visit
- Features: HTTP/TCP/Ping monitoring, notifications, status pages, 90+ integrations

### Heimdall Dashboard
Beautiful application dashboard and homepage for all your self-hosted services.

```bash
ansible-playbook playbooks/setup-heimdall.yml
```

**Access**: http://YOUR_SERVER:8090
- Setup: Click settings (⚙️) to add applications
- Features: Beautiful icons, search, widgets, themes, mobile-responsive

### ntfy Push Notifications
Simple, self-hosted push notification server for all your services.

```bash
ansible-playbook playbooks/setup-ntfy.yml
```

**Access**: https://ntfy.sudosallie.com
- SSL enabled via Traefik with automatic Let's Encrypt certificates  
- Features: Mobile apps, webhooks, priorities, attachments, email bridge
- HTTP redirects to HTTPS automatically

## Configuration

### Port Management

Default port assignments (configurable in `inventory/group_vars/all.yml`):

| Service               | Ports                    |
|-----------------------|--------------------------|
| Nginx Proxy Manager   | 80, 443, 8181           |
| Traefik              | 8080, 8443, 8180        |
| Netdata              | 19999                   |
| WordPress            | 8082                    |
| NextCloud            | 8083                    |
| Pi-hole              | 8084 (web), 5353 (DNS)  |
| WireGuard            | 8085 (web), 51820 (VPN) |
| n8n                  | 5678                    |
| Portainer            | 9000                    |
| Uptime Kuma          | 3001                    |
| Heimdall             | 8090                    |
| ntfy                 | 443 (HTTPS)             |

### Security Features

- ✅ Docker daemon secured (no TCP exposure)
- ✅ Official Docker CE installation
- ✅ Proper container isolation
- ✅ Named volumes for data persistence
- ✅ Non-root container execution where possible
- ✅ Regular security updates supported

### Data Persistence

All services use Docker named volumes for data persistence:
- **Nginx Proxy Manager**: Configuration and SSL certificates
- **Netdata**: Metrics and configuration
- **Traefik**: ACME certificates and configuration
- **WordPress**: Website files and database
- **NextCloud**: User files, configuration, and database
- **Pi-hole**: DNS logs, blocklists, and configuration
- **WireGuard**: VPN configurations, client keys, and connection logs

## Troubleshooting

### Check Ansible syntax
```bash
ansible-playbook --syntax-check playbooks/PLAYBOOK_NAME.yml
```

### Verify connectivity
```bash
ansible servers -m ping
```

### Check Docker status
```bash
ansible servers -m shell -a "docker ps"
```

### View service logs
```bash
# On target server
docker-compose -f /opt/SERVICE_NAME/docker-compose.yml logs -f
```

## Development

To contribute or modify this project:

1. Test changes with `--check` mode:
   ```bash
   ansible-playbook --check playbooks/PLAYBOOK_NAME.yml
   ```

2. Use `--diff` to see what would change:
   ```bash
   ansible-playbook --diff --check playbooks/PLAYBOOK_NAME.yml
   ```

## Security Notes

- Change default passwords after installation
- Configure firewalls appropriately for your services
- Regularly update Docker images
- Monitor security advisories for the services you deploy
- Use strong passwords and consider implementing additional authentication

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review Ansible and Docker logs
3. Ensure all prerequisites are met
