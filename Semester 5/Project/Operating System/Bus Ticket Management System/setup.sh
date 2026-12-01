#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"

# XAMPP MySQL client location
MYSQL="/c/xampp/mysql/bin/mysql.exe"

# Check whether MySQL client exists
if [[ ! -f "$MYSQL" ]]; then
    echo "Error: mysql.exe not found."
    echo "Please check your XAMPP installation path."
    exit 1
fi

read -r -p "MySQL username [root]: " DB_USER
DB_USER=${DB_USER:-root}

read -r -s -p "MySQL password (blank if none): " DB_PASS
echo

if [[ -n "$DB_PASS" ]]; then
    "$MYSQL" -u "$DB_USER" -p"$DB_PASS" \
        < "$ROOT/database/schema.sql"
else
    "$MYSQL" -u "$DB_USER" \
        < "$ROOT/database/schema.sql"
fi

echo "Database created successfully!"
echo "Run ./main.sh to start the system."