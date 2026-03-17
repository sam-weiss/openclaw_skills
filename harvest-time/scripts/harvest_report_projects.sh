#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/_harvest_common.sh"

FROM_DATE=""
TO_DATE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --from) FROM_DATE="$2"; shift 2 ;;
    --to) TO_DATE="$2"; shift 2 ;;
    *) echo "{\"error\": \"Unknown option: $1\"}" >&2; exit 1 ;;
  esac
done

if [ -z "$FROM_DATE" ] || [ -z "$TO_DATE" ]; then
  echo '{"error": "Both --from and --to are required (format: YYYYMMDD)"}' >&2
  exit 1
fi

URL="${HARVEST_API_BASE}/reports/time/projects?from=${FROM_DATE}&to=${TO_DATE}"
RESULTS=$(harvest_get_all "$URL" "results")
echo "{\"from\": \"${FROM_DATE}\", \"to\": \"${TO_DATE}\", \"results\": ${RESULTS}}" | jq '.'
