# Ansible Infrastructure Automation

A collection of Ansible projects I use to explore VPS bootstrapping, security hardening, managed hosting, backups, and self-hosted applications.

This repository is both a portfolio project and a reusable foundation. Environment-specific inventories, customer data, and secrets are never committed. All included `*.example.ini` and `*.example.yml` files use reserved example data only.

## Projects

| Project | Purpose | Topics |
| --- | --- | --- |
| `vps-bootstrap` | Prepare a new VPS | SSH hardening, UFW, Docker, monitoring |
| `ansible-vps-setup` | Configure general-purpose servers | packages, Fail2ban, Zsh, HestiaCP |
| `selfhosted-ansible` | Deploy self-hosted services | Traefik, Grafana, n8n, Nextcloud, WireGuard |
| `managed-hosting` | Manage hosting environments | WordPress, staging, caching, backups |
| `rclone-hestiacp-vps` | Automate off-site backups | rclone, retention, cron |
| `openwebui-ansible` | Deploy an Open WebUI stack | Docker, Ollama, Traefik |
| `hestiacp-web-templates` | Manage web templates | Nginx, Apache, HestiaCP |
| `ansible-hosting-platform-setup` | Build a hosting platform | Nginx, PHP, MySQL, SSL, WHMCS |

## Safe usage

1. Copy the example files for the project you want to use:

   ```bash
   cp vps-bootstrap/inventory.example.ini vps-bootstrap/inventory.ini
   ```

2. Add real hosts only to the ignored local file.
3. Store passwords, tokens, and licences in Ansible Vault, never directly in a playbook:

   ```bash
   cp ansible-hosting-platform-setup/group_vars/vps/vault.example.yml \
      ansible-hosting-platform-setup/group_vars/vps/vault.yml
   ansible-vault encrypt ansible-hosting-platform-setup/group_vars/vps/vault.yml
   ```

4. Run the safety check before committing:

   ```bash
   ./scripts/check-sensitive-data.sh
   ```

See [SECURITY.md](SECURITY.md) for the repository's security rules and the limitations of the automated check.

## Status

This repository is active work in progress. Roles and playbooks vary in maturity; review their variables and run against a test server with `--check` first.

