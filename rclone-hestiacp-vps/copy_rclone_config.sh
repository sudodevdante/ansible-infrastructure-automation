#!/usr/bin/env bash
set -euo pipefail

# Configure users locally. Do not commit real account names.
USERS=("deploy" "webuser")
ROOT_CONFIG="/root/.config/rclone/rclone.conf"

if [[ ! -f "$ROOT_CONFIG" ]]; then
  printf 'Rclone configuration not found: %s\n' "$ROOT_CONFIG" >&2
  exit 1
fi

for user in "${USERS[@]}"; do
  sudo install -d -m 700 -o "$user" -g "$user" "/home/$user/.config/rclone"
  sudo install -m 600 -o "$user" -g "$user" "$ROOT_CONFIG" "/home/$user/.config/rclone/rclone.conf"
done

printf 'Rclone configuration copied to the configured local accounts.\n'
