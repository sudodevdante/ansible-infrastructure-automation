# Rclone HestiaCP WordPress Backups

Ansible roles for creating daily WordPress backups and uploading them to any cloud provider supported by rclone. The configuration supports multiple sites, Unix accounts, remotes, and both local and remote retention.

## Configuration

Copy the safe examples first:

```bash
cp inventory/inventory.example.ini inventory/inventory.ini
cp inventory/host_vars/backup-demo.example.yml inventory/host_vars/backup-demo.yml
```

Rename the host variables file to match the host alias in the inventory. Both local files are excluded by the root `.gitignore`.

Configure rclone interactively on the target server. Never commit `rclone.conf`, client secrets, or cloud tokens.

## Running the playbook

```bash
ansible-playbook -i inventory/inventory.ini playbook.yml --check
ansible-playbook -i inventory/inventory.ini playbook.yml
```

For each site, the roles export the database, archive `wp-content`, upload both files to the selected remote, and retain the two newest files of each type.

## Important variables

| Variable | Meaning |
| --- | --- |
| `sites` | Sites to back up |
| `default_user` | Unix account used when a site has no dedicated account |
| `default_rclone_remote` | Remote used when a site has no dedicated remote |
| `backup_time` | Cron schedule for the daily backup |
| `remote_path` | Optional destination path for each site |

