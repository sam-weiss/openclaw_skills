#!/usr/bin/env bash
set -euo pipefail

API_BASE="https://api.mercury.com/api/v1"

if [ -z "${MERCURY_API_TOKEN:-}" ]; then
  echo '{"error": "MERCURY_API_TOKEN environment variable is not set"}' >&2
  exit 1
fi

ACCOUNT_ID="${1:?Usage: mercury_statements.sh <ACCOUNT_ID>}"

curl -s --fail-with-body \
  -H "Authorization: Bearer ${MERCURY_API_TOKEN}" \
  -H "Accept: application/json" \
  "${API_BASE}/account/${ACCOUNT_ID}/statements" | jq '.'
