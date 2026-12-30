#!/usr/bin/env bash
# Sao luu CSDL PostgreSQL DT11Jobs bang pg_dump dinh dang custom (.dump).
# Phu trach: Le Viet Anh (Issue #12 - M4).
set -euo pipefail

CONTAINER="${CONTAINER:-dt11postgres}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
OUT_DIR="${1:-$SCRIPT_DIR/banluu}"

if [ -f "$REPO_ROOT/.env" ]; then
  # shellcheck disable=SC1091
  set -a
  source "$REPO_ROOT/.env"
  set +a
fi

PG_USER="${POSTGRES_USER:-postgres}"
PG_DB="${POSTGRES_DB:-tuyendungdt11}"
mkdir -p "$OUT_DIR"

TS="$(date +%Y%m%d_%H%M%S)"
TMP_DUMP="/tmp/dt11_backup_${TS}.dump"
OUT_FILE="$OUT_DIR/dt11_${PG_DB}_${TS}.dump"

echo "[1/2] Dang sao luu CSDL '$PG_DB' tu container '$CONTAINER'..."
docker exec "$CONTAINER" pg_dump -U "$PG_USER" -d "$PG_DB" -Fc -f "$TMP_DUMP"
docker cp "${CONTAINER}:${TMP_DUMP}" "$OUT_FILE"
docker exec "$CONTAINER" rm -f "$TMP_DUMP"

echo "[2/2] Sao luu thanh cong: $OUT_FILE"
