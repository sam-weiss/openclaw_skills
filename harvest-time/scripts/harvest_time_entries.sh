#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/_harvest_common.sh"

# Default: last 30 days
FROM_DATE=$(date -u -v-30d +%Y-%m-%d 2>/dev/null || date -u -d "30 days ago" +%Y-%m-%d)
TO_DATE=$(date -u +%Y-%m-%d)
USER_ID=""
PROJECT_ID=""
CLIENT_ID=""
IS_BILLABLE=""
IS_RUNNING=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --from) FROM_DATE="$2"; shift 2 ;;
    --to) TO_DATE="$2"; shift 2 ;;
    --user-id) USER_ID="$2"; shift 2 ;;
    --project-id) PROJECT_ID="$2"; shift 2 ;;
    --client-id) CLIENT_ID="$2"; shift 2 ;;
    --is-billable) IS_BILLABLE="$2"; shift 2 ;;
    --is-running) IS_RUNNING="$2"; shift 2 ;;
    *) echo "{\"error\": \"Unknown option: $1\"}" >&2; exit 1 ;;
  esac
done

PARAMS="from=${FROM_DATE}&to=${TO_DATE}"
[ -n "$USER_ID" ] && PARAMS="${PARAMS}&user_id=${USER_ID}"
[ -n "$PROJECT_ID" ] && PARAMS="${PARAMS}&project_id=${PROJECT_ID}"
[ -n "$CLIENT_ID" ] && PARAMS="${PARAMS}&client_id=${CLIENT_ID}"
[ -n "$IS_BILLABLE" ] && PARAMS="${PARAMS}&is_billable=${IS_BILLABLE}"
[ -n "$IS_RUNNING" ] && PARAMS="${PARAMS}&is_running=${IS_RUNNING}"

URL="${HARVEST_API_BASE}/time_entries?${PARAMS}"
ENTRIES=$(harvest_get_all "$URL" "time_entries")
TOTAL=$(echo "$ENTRIES" | jq 'length')

echo "{\"total\": ${TOTAL}, \"from\": \"${FROM_DATE}\", \"to\": \"${TO_DATE}\", \"time_entries\": ${ENTRIES}}" | jq '.'
