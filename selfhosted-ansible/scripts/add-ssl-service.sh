#!/bin/bash

# Script to quickly add new SSL-enabled services to your setup
# Usage: ./add-ssl-service.sh service-name image:tag internal-port

set -e

SERVICE_NAME="$1"
IMAGE="$2"
INTERNAL_PORT="${3:-80}"
DOMAIN="sudosallie.com"

if [ -z "$SERVICE_NAME" ] || [ -z "$IMAGE" ]; then
    echo "❌ Usage: $0 <service-name> <image:tag> [internal-port]"
    echo ""
    echo "📋 Examples:"
    echo "  $0 grafana grafana/grafana:latest 3000"
    echo "  $0 plausible plausible/analytics:latest 8000"
    echo "  $0 vaultwarden vaultwarden/server:latest 80"
    echo ""
    exit 1
fi

echo "🚀 Adding SSL-enabled service: $SERVICE_NAME"
echo "🖼️  Image: $IMAGE"
echo "🔌 Port: $INTERNAL_PORT"
echo "🌐 Domain: https://$SERVICE_NAME.$DOMAIN"
echo ""

# Create role directory structure
ROLE_DIR="roles/$SERVICE_NAME"
mkdir -p "$ROLE_DIR"/{defaults,tasks,templates,handlers,meta}

# Create defaults/main.yml
cat > "$ROLE_DIR/defaults/main.yml" << EOF
---
# Default variables for $SERVICE_NAME role
${SERVICE_NAME}_path: /opt/$SERVICE_NAME
${SERVICE_NAME}_image: $IMAGE
${SERVICE_NAME}_container_name: $SERVICE_NAME
${SERVICE_NAME}_internal_port: $INTERNAL_PORT

# Restart policy
${SERVICE_NAME}_restart_policy: unless-stopped

# Environment variables (customize as needed)
${SERVICE_NAME}_env: {}
EOF

# Create tasks/main.yml
cat > "$ROLE_DIR/tasks/main.yml" << EOF
---
- name: Create $SERVICE_NAME directory
  file:
    path: "{{ ${SERVICE_NAME}_path }}"
    state: directory
    mode: '0755'

- name: Ensure Traefik external network exists
  community.docker.docker_network:
    name: traefik
    driver: bridge

- name: Deploy $SERVICE_NAME docker-compose file
  template:
    src: docker-compose.yml.j2
    dest: "{{ ${SERVICE_NAME}_path }}/docker-compose.yml"
  notify: restart $SERVICE_NAME

- name: Start $SERVICE_NAME service
  community.docker.docker_compose_v2:
    project_src: "{{ ${SERVICE_NAME}_path }}"
    state: present

- name: Wait for $SERVICE_NAME to be ready via SSL
  uri:
    url: "https://$SERVICE_NAME.{{ domain_name }}"
    method: GET
    status_code: 200
    validate_certs: false
  register: ${SERVICE_NAME}_status
  until: ${SERVICE_NAME}_status.status == 200
  retries: 15
  delay: 10
  ignore_errors: true

- name: Display $SERVICE_NAME access information
  debug:
    msg: |
      🎉 $SERVICE_NAME is now available at: https://$SERVICE_NAME.{{ domain_name }}
      
      🔒 SSL: Automatic Let's Encrypt certificate
      🌐 HTTP redirects to HTTPS automatically
      
      ⚙️ Management:
      • Logs: docker-compose -f {{ ${SERVICE_NAME}_path }}/docker-compose.yml logs -f
      • Restart: docker-compose -f {{ ${SERVICE_NAME}_path }}/docker-compose.yml restart
      • Stop: docker-compose -f {{ ${SERVICE_NAME}_path }}/docker-compose.yml down
      
      📋 Don't forget to add DNS A record:
      Name: $SERVICE_NAME
      Type: A
      Value: YOUR_SERVER_IP
EOF

# Create docker-compose template
cat > "$ROLE_DIR/templates/docker-compose.yml.j2" << EOF
services:
  $SERVICE_NAME:
    image: "{{ ${SERVICE_NAME}_image }}"
    container_name: "{{ ${SERVICE_NAME}_container_name }}"
    restart: "{{ ${SERVICE_NAME}_restart_policy }}"
    
    # Expose internal port (no external port mapping needed)
    expose:
      - "{{ ${SERVICE_NAME}_internal_port }}"
    
    # SSL via Traefik
    labels:
      - "traefik.enable=true"
      - "traefik.docker.network=traefik"
      - "traefik.http.routers.$SERVICE_NAME.rule=Host(\`$SERVICE_NAME.{{ domain_name }}\`)"
      - "traefik.http.routers.$SERVICE_NAME.entrypoints=websecure"
      - "traefik.http.routers.$SERVICE_NAME.tls.certresolver=letsencrypt"
      - "traefik.http.services.$SERVICE_NAME.loadbalancer.server.port={{ ${SERVICE_NAME}_internal_port }}"
      
      # HTTP to HTTPS redirect
      - "traefik.http.routers.$SERVICE_NAME-http.rule=Host(\`$SERVICE_NAME.{{ domain_name }}\`)"
      - "traefik.http.routers.$SERVICE_NAME-http.entrypoints=web"
      - "traefik.http.routers.$SERVICE_NAME-http.middlewares=redirect-to-https"
      - "traefik.http.middlewares.redirect-to-https.redirectscheme.scheme=https"
    
    # Environment variables
{% if ${SERVICE_NAME}_env | length > 0 %}
    environment:
{% for key, value in ${SERVICE_NAME}_env.items() %}
      {{ key }}: "{{ value }}"
{% endfor %}
{% endif %}
    
    # Data persistence
    volumes:
      - ${SERVICE_NAME}_data:/data
    
    # Networks
    networks:
      - traefik      # External network for SSL
      - $SERVICE_NAME # Internal network
    
    # Security
    security_opt:
      - no-new-privileges:true

networks:
  traefik:
    external: true
  $SERVICE_NAME:
    driver: bridge

volumes:
  ${SERVICE_NAME}_data:
EOF

# Create handlers
cat > "$ROLE_DIR/handlers/main.yml" << EOF
---
- name: restart $SERVICE_NAME
  community.docker.docker_compose_v2:
    project_src: "{{ ${SERVICE_NAME}_path }}"
    state: present
    recreate: always
EOF

# Create meta
cat > "$ROLE_DIR/meta/main.yml" << EOF
---
galaxy_info:
  author: "Selfhosted Ansible Setup"
  description: "Deploy $SERVICE_NAME with automatic SSL"
  license: MIT
  min_ansible_version: "2.9"

dependencies:
  - role: docker
EOF

# Create playbook
cat > "playbooks/setup-$SERVICE_NAME.yml" << EOF
---
- name: Deploy $SERVICE_NAME with SSL
  hosts: new
  become: yes
  gather_facts: yes
  
  roles:
    - docker
    - $SERVICE_NAME

  post_tasks:
    - name: Show $SERVICE_NAME SSL information
      debug:
        msg: |
          ================================================================
          🎉 $SERVICE_NAME Successfully Deployed with SSL!
          ================================================================
          
          🌐 HTTPS Access: https://$SERVICE_NAME.{{ domain_name }}
          🔒 SSL Certificate: Automatic Let's Encrypt
          🔄 HTTP → HTTPS: Automatic redirect
          
          📋 DNS Configuration Required:
          Add this A record to your DNS:
          
          Name: $SERVICE_NAME
          Type: A  
          Value: {{ ansible_default_ipv4.address }}
          TTL: 300
          
          ⏱️ Wait 5-15 minutes for DNS propagation
          ✅ Then access: https://$SERVICE_NAME.$DOMAIN
          
          🛠️ Management Commands:
          • Deploy: ansible-playbook playbooks/setup-$SERVICE_NAME.yml -l new
          • Logs: docker-compose -f /opt/$SERVICE_NAME/docker-compose.yml logs -f
          • Restart: docker-compose -f /opt/$SERVICE_NAME/docker-compose.yml restart
          
          ================================================================
EOF

echo "✅ Role created: roles/$SERVICE_NAME"
echo "✅ Playbook created: playbooks/setup-$SERVICE_NAME.yml"
echo ""
echo "🚀 Next Steps:"
echo "1️⃣  Customize environment variables in roles/$SERVICE_NAME/defaults/main.yml"
echo "2️⃣  Deploy: ansible-playbook playbooks/setup-$SERVICE_NAME.yml -l new"
echo "3️⃣  Add DNS A record: $SERVICE_NAME.sudosallie.com → YOUR_SERVER_IP"
echo "4️⃣  Access: https://$SERVICE_NAME.sudosallie.com"
echo ""
echo "🎯 Automatic SSL will be configured via Traefik!" 