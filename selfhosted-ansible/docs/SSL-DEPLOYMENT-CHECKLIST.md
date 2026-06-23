# SSL deployment checklist

## Before deployment

- Point the domain to the server; use only `192.0.2.60` in documentation.
- Copy `inventory/group_vars/all.example.yml` to the ignored `all.yml`.
- Set `domain_name` and `acme_email` locally, for example `admin@example.com`.
- Confirm that ports 80 and 443 are reachable.
- Store DNS provider tokens in Ansible Vault or an external secret manager.

## Verification

```bash
dig +short service.example.com
curl -I https://service.example.com
```

Run the first deployment with `--check`, then verify certificate renewal and container logs.

