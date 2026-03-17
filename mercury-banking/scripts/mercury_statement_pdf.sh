#!/usr/bin/env bash
set -euo pipefail

API_BASE="https://api.mercury.com/api/v1"

if [ -z "${MERCURY_API_TOKEN:-}" ]; then
  echo '{"error": "MERCURY_API_TOKEN environment variable is not set"}' >&2
  exit 1
fi

ACCOUNT_ID="${1:?Usage: mercury_statement_pdf.sh <ACCOUNT_ID> <STATEMENT_ID> <OUTPUT_PATH>}"
STATEMENT_ID="${2:?Usage: mercury_statement_pdf.sh <ACCOUNT_ID> <STATEMENT_ID> <OUTPUT_PATH>}"
OUTPUT_PATH="${3:?Usage: mercury_statement_pdf.sh <ACCOUNT_ID> <STATEMENT_ID> <OUTPUT_PATH>}"

curl -s --fail-with-body \
  -H "Authorization: Bearer ${MERCURY_API_TOKEN}" \
  -H "Accept: application/pdf" \
  -o "${OUTPUT_PATH}" \
  "${API_BASE}/account/${ACCOUNT_ID}/statements/${STATEMENT_ID}/pdf"

echo "{\"success\": true, \"path\": \"${OUTPUT_PATH}\"}"
