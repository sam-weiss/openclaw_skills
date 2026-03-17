#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/_harvest_common.sh"

IS_ACTIVE="true"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --is-active) IS_ACTIVE="$2"; shift 2 ;;
    *) echo "{\"error\": \"Unknown option: $1\"}" >&2; exit 1 ;;
  esac
done

URL="${HARVEST_API_BASE}/projects?is_active=${IS_ACTIVE}"
PROJECTS=$(harvest_get_all "$URL" "projects")
TOTAL=$(echo "$PROJECTS" | jq 'length')
echo "{\"total\": ${TOTAL}, \"projects\": ${PROJECTS}}" | jq '.'
