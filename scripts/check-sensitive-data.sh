#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
status=0

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if git ls-files | rg '(^|/)(inventory\.ini|hosts\.ini|vault\.ya?ml|secrets\.ya?ml|rclone\.conf)$|(^|/)(id_rsa|id_ed25519)|\.(pem|key|p12|pfx)$'; then
    printf 'Git is tracking a file that must not be published.\n' >&2
    status=1
  fi

  if git grep -n -I -i -E \
    'BEGIN (RSA|OPENSSH|EC|DSA) PRIVATE KEY|ansible_(ssh|become)_pass[[:space:]]*[:=]' \
    -- ':!*.example.*' ':!README.md' ':!SECURITY.md' ':!scripts/check-sensitive-data.sh'; then
    printf 'Possible hardcoded secret found; review the lines above.\n' >&2
    status=1
  fi
else
  for forbidden in inventory.ini hosts.ini vault.yml vault.yaml secrets.yml secrets.yaml rclone.conf; do
    if find . -type f -name "$forbidden" -not -path './.git/*' | grep -q .; then
      printf 'Non-publishable file found: %s\n' "$forbidden" >&2
      status=1
    fi
  done

  if find . -type f \( -name '*.pem' -o -name '*.key' -o -name 'id_rsa*' -o -name 'id_ed25519*' \) -not -path './.git/*' | grep -q .; then
    printf 'Possible private-key file found.\n' >&2
    status=1
  fi

  if rg -n -i --glob '!*.example.*' --glob '!README.md' --glob '!SECURITY.md' \
    --glob '!scripts/check-sensitive-data.sh' --glob '!**/.git/**' \
    'BEGIN (RSA|OPENSSH|EC|DSA) PRIVATE KEY|ansible_(ssh|become)_pass[[:space:]]*[:=]' .; then
    printf 'Possible hardcoded secret found; review the lines above.\n' >&2
    status=1
  fi
fi

if (( status != 0 )); then
  exit "$status"
fi

printf 'No obvious sensitive files or patterns found.\n'
