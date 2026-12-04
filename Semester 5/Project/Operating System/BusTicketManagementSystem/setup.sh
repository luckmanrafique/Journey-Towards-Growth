#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
find_mysql() {
  if command -v mysql >/dev/null 2>&1; then command -v mysql; return; fi
  for p in /c/xampp/mysql/bin/mysql.exe /c/xampp/mysql/bin/mysql /opt/lampp/bin/mysql; do
    [[ -x "$p" ]] && { printf '%s\n' "$p"; return; }
  done
  return 1
}
MYSQL="${MYSQL:-$(find_mysql || true)}"
if [[ -z "$MYSQL" ]]; then
  echo 'MySQL client not found. Start XAMPP and install/use its mysql client.' >&2
  exit 1
fi
read -r -p 'MySQL host [127.0.0.1]: ' DB_HOST; DB_HOST=${DB_HOST:-127.0.0.1}
read -r -p 'MySQL port [3306]: ' DB_PORT; DB_PORT=${DB_PORT:-3306}
read -r -p 'MySQL username [root]: ' DB_USER; DB_USER=${DB_USER:-root}
read -r -s -p 'MySQL password (blank if none): ' DB_PASS; echo
args=(-h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER")
[[ -n "$DB_PASS" ]] && args+=("-p$DB_PASS")
"$MYSQL" "${args[@]}" < "$ROOT/database/schema.sql"
echo 'Database initialized successfully.'
echo 'Default application login: admin / admin123'
echo 'Change the default password after your first login.'
echo "Run: DB_HOST='$DB_HOST' DB_PORT='$DB_PORT' DB_USER='$DB_USER' $ROOT/main.sh"
