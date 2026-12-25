#!/usr/bin/env sh
# PostgreSQL zaxira nusxasi. Cron misoli (har kuni 03:00):
#   0 3 * * * cd /opt/gul && ./scripts/backup.sh >> backups/backup.log 2>&1
set -eu
cd "$(dirname "$0")/.."
. ./.env
mkdir -p backups
FILE="backups/gul_$(date +%Y%m%d_%H%M%S).sql.gz"
docker compose exec -T db pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB" | gzip > "$FILE"
# 14 kundan eski nusxalarni o'chirish
find backups -name 'gul_*.sql.gz' -mtime +14 -delete
echo "Zaxira saqlandi: $FILE"
