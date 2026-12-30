#!/usr/bin/env bash
# Phuc hoi CSDL PostgreSQL DT11Jobs tu tep .dump bang pg_restore.
# Phu trach: Le Viet Anh (Issue #12 - M4).
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Cach dung: $0 <duong_dan_tep_dump>"
  exit 1
fi

DUMP_FILE="$1"
if [ ! -f "$DUMP_FILE" ]; then
  echo "Khong tim thay tep sao luu: $DUMP_FILE"
  exit 1
fi

CONTAINER="${CONTAINER:-dt11postgres}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

if [ -f "$REPO_ROOT/.env" ]; then
  # shellcheck disable=SC1091
  set -a
  source "$REPO_ROOT/.env"
  set +a
fi

PG_USER="${POSTGRES_USER:-postgres}"
PG_DB="${POSTGRES_DB:-tuyendungdt11}"
TMP_DUMP="/tmp/dt11_restore_$(date +%Y%m%d_%H%M%S).dump"

echo "[1/3] Dang chep tep sao luu vao container '$CONTAINER'..."
docker cp "$DUMP_FILE" "${CONTAINER}:${TMP_DUMP}"

echo "[2/3] Dang chay pg_restore --clean --if-exists vao '$PG_DB'..."
docker exec "$CONTAINER" pg_restore -U "$PG_USER" -d "$PG_DB" --clean --if-exists --no-owner "$TMP_DUMP"
docker exec "$CONTAINER" rm -f "$TMP_DUMP"

echo "[3/3] Kiem tra so luong ban ghi sau phuc hoi:"
docker exec "$CONTAINER" psql -U "$PG_USER" -d "$PG_DB" -c "SELECT 'nguoidung' AS bang, COUNT(*) FROM nguoidung UNION ALL SELECT 'vieclam', COUNT(*) FROM vieclam UNION ALL SELECT 'donungtuyen', COUNT(*) FROM donungtuyen;"
