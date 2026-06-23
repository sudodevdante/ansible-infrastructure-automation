# Security policy

This public repository must not contain production inventories, customer names, real domains, IP addresses, keys, or credentials.

## Rules

- Commit only files containing example values such as `example.com` and addresses from the documentation ranges `192.0.2.0/24`, `198.51.100.0/24`, and `203.0.113.0/24`.
- Store secrets in an encrypted Ansible Vault file or an external secret manager.
- Keep local inventories, host variables, rclone configuration, and `.env` files outside Git.
- Run `./scripts/check-sensitive-data.sh` before committing.
- Inspect the complete Git history before publishing. Removing a value from the current version does not remove it from previous commits.

The check script is a safety net, not proof that a repository is guaranteed to be free of sensitive information. Always review the staged diff manually before publishing.

