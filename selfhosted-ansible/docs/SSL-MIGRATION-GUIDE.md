# 🔒 SSL Migration Guide - Update Existing Services

## Quick Migration for Existing Services

### 1️⃣ Update Docker Compose Template

**FROM** (old port-based):
```yaml
services:
  your-service:
    ports:
      - "8080:80"
```

**TO** (SSL-enabled):
```yaml
services:
  your-service:
    expose:
      - "80"
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.your-service.rule=Host(`your-service.{{ domain_name }}`)"
      - "traefik.http.routers.your-service.entrypoints=websecure"
      - "traefik.http.routers.your-service.tls.certresolver=letsencrypt"
      - "traefik.http.services.your-service.loadbalancer.server.port=80"
      
      # HTTP to HTTPS redirect
      - "traefik.http.routers.your-service-http.rule=Host(`your-service.{{ domain_name }}`)"
      - "traefik.http.routers.your-service-http.entrypoints=web"
      - "traefik.http.routers.your-service-http.middlewares=redirect-to-https"
      - "traefik.http.middlewares.redirect-to-https.redirectscheme.scheme=https"
    networks:
      - traefik
      - your-service

networks:
  traefik:
    external: true
  your-service:
    driver: bridge
```

### 2️⃣ Update Health Check

**FROM**:
```yaml
- name: Wait for service to be ready
  uri:
    url: "http://{{ ansible_default_ipv4.address }}:8080"
```

**TO**:
```yaml
- name: Wait for service to be ready via SSL
  uri:
    url: "https://your-service.{{ domain_name }}"
    validate_certs: false
```

### 3️⃣ Update README/Documentation

**FROM**: `http://YOUR_SERVER:8080`
**TO**: `https://your-service.sudosallie.com`

---

## 🎯 Services Ready for SSL Migration

Based on your current setup:

### ✅ Already SSL-Enabled:
- ✅ **ntfy** - `https://ntfy.sudosallie.com`

### 🔄 Ready to Migrate:
- 🔄 **Heimdall** → `https://heimdall.sudosallie.com`
- 🔄 **Portainer** → `https://portainer.sudosallie.com`  
- 🔄 **Uptime Kuma** → `https://uptime.sudosallie.com`
- 🔄 **n8n** → `https://n8n.sudosallie.com`
- 🔄 **NextCloud** → `https://nextcloud.sudosallie.com`
- 🔄 **WordPress** → `https://wordpress.sudosallie.com`
- 🔄 **Pi-hole** → `https://pihole.sudosallie.com`
- 🔄 **WireGuard** → `https://wireguard.sudosallie.com`
- 🔄 **Netdata** → `https://netdata.sudosallie.com`

### 🚀 Migration Commands:

```bash
# Migrate Heimdall to SSL
ansible-playbook playbooks/setup-heimdall.yml -l new

# Migrate Portainer to SSL  
ansible-playbook playbooks/setup-portainer.yml -l new

# And so on...
```

---

## 🆕 NEW Services (Super Easy)

For any NEW service you want to add:

```bash
# Generate complete SSL-enabled service
./scripts/add-ssl-service.sh grafana grafana/grafana:latest 3000

# Deploy it
ansible-playbook playbooks/setup-grafana.yml -l new

# Add DNS record: grafana.sudosallie.com → YOUR_SERVER_IP
# Done! https://grafana.sudosallie.com
```

---

## 🎯 The Power of Your Setup

**What you have now**:
- ✅ **Traefik** - Automatic SSL termination
- ✅ **Let's Encrypt** - Free SSL certificates  
- ✅ **Auto-renewal** - Certificates never expire
- ✅ **HTTP → HTTPS** - Automatic redirects
- ✅ **Template System** - 1-command service creation

**Adding SSL to ANY service now takes 3 steps**:
1. Run script → generates complete role
2. Deploy playbook → automatic SSL
3. Add DNS record → done!

**From 0 to HTTPS in 5 minutes!** 🚀 