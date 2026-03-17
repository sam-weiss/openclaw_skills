#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/_harvest_common.sh"

URL="${HARVEST_API_BASE}/tasks?is_active=true"
TASKS=$(harvest_get_all "$URL" "tasks")
TOTAL=$(echo "$TASKS" | jq 'length')
echo "{\"total\": ${TOTAL}, \"tasks\": ${TASKS}}" | jq '.'
