#!/usr/bin/env bash
set -euo pipefail

API_BASE="https://api.mercury.com/api/v1"

if [ -z "${MERCURY_API_TOKEN:-}" ]; then
  echo '{"error": "MERCURY_API_TOKEN environment variable is not set"}' >&2
  exit 1
fi

# Default date range: last 30 days
FROM_DATE=$(date -u -d "30 days ago" +%Y-%m-%d 2>/dev/null || date -u -v-30d +%Y-%m-%d)
TO_DATE=$(date -u +%Y-%m-%d)
ACCOUNT_ID=""
SEARCH=""
STATUS=""
LIMIT=500
OFFSET=0

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --from) FROM_DATE="$2"; shift 2 ;;
    --to) TO_DATE="$2"; shift 2 ;;
    --account-id) ACCOUNT_ID="$2"; shift 2 ;;
    --search) SEARCH="$2"; shift 2 ;;
    --status) STATUS="$2"; shift 2 ;;
    --limit) LIMIT="$2"; shift 2 ;;
    --offset) OFFSET="$2"; shift 2 ;;
    *) echo "{\"error\": \"Unknown option: $1\"}" >&2; exit 1 ;;
  esac
done

# Build URL
if [ -n "$ACCOUNT_ID" ]; then
  URL="${API_BASE}/account/${ACCOUNT_ID}/transactions"
else
  URL="${API_BASE}/transactions"
fi

# Build query params
PARAMS="limit=${LIMIT}&offset=${OFFSET}"
[ -n "$FROM_DATE" ] && PARAMS="${PARAMS}&start=${FROM_DATE}"
[ -n "$TO_DATE" ] && PARAMS="${PARAMS}&end=${TO_DATE}"
[ -n "$SEARCH" ] && PARAMS="${PARAMS}&search=$(python3 -c "import urllib.parse; print(urllib.parse.quote('${SEARCH}'))")"
[ -n "$STATUS" ] && PARAMS="${PARAMS}&status=${STATUS}"

# Fetch with pagination — collect all results
ALL_TRANSACTIONS="[]"
CURRENT_OFFSET=$OFFSET

while true; do
  CURRENT_PARAMS="${PARAMS}&offset=${CURRENT_OFFSET}"
  RESPONSE=$(curl -s --fail-with-body \
    -H "Authorization: Bearer ${MERCURY_API_TOKEN}" \
    -H "Accept: application/json" \
    "${URL}?${CURRENT_PARAMS}")

  # Extract transactions from response
  BATCH=$(echo "$RESPONSE" | jq '.transactions // []')
  BATCH_COUNT=$(echo "$BATCH" | jq 'length')

  # Merge into accumulator
  ALL_TRANSACTIONS=$(echo "$ALL_TRANSACTIONS" "$BATCH" | jq -s '.[0] + .[1]')

  # If we got fewer than LIMIT, we've reached the end
  if [ "$BATCH_COUNT" -lt "$LIMIT" ]; then
    break
  fi

  CURRENT_OFFSET=$((CURRENT_OFFSET + LIMIT))
done

TOTAL=$(echo "$ALL_TRANSACTIONS" | jq 'length')
echo "{\"total\": ${TOTAL}, \"from\": \"${FROM_DATE}\", \"to\": \"${TO_DATE}\", \"transactions\": ${ALL_TRANSACTIONS}}" | jq '.'
