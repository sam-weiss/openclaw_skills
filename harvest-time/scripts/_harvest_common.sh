#!/usr/bin/env bash
# Shared Harvest API config — sourced by other scripts, not run directly.

HARVEST_API_BASE="https://api.harvestapp.com/v2"

if [ -z "${HARVEST_ACCESS_TOKEN:-}" ]; then
  echo '{"error": "HARVEST_ACCESS_TOKEN environment variable is not set"}' >&2
  exit 1
fi

if [ -z "${HARVEST_ACCOUNT_ID:-}" ]; then
  echo '{"error": "HARVEST_ACCOUNT_ID environment variable is not set"}' >&2
  exit 1
fi

HARVEST_UA="${HARVEST_USER_AGENT:-OpenClawCFO (admin@example.com)}"

harvest_get() {
  local url="$1"
  curl -s --fail-with-body \
    -H "Authorization: Bearer ${HARVEST_ACCESS_TOKEN}" \
    -H "Harvest-Account-Id: ${HARVEST_ACCOUNT_ID}" \
    -H "User-Agent: ${HARVEST_UA}" \
    -H "Accept: application/json" \
    "$url"
}

# Paginate through all results for a given URL and array key.
# Usage: harvest_get_all "https://api.../v2/time_entries?from=..." "time_entries"
harvest_get_all() {
  local base_url="$1"
  local array_key="$2"
  local all_results="[]"
  local page=1
  local per_page=100
  local separator="?"

  # Check if URL already has query params
  if [[ "$base_url" == *"?"* ]]; then
    separator="&"
  fi

  while true; do
    local url="${base_url}${separator}page=${page}&per_page=${per_page}"
    local response
    response=$(harvest_get "$url")

    local batch
    batch=$(echo "$response" | jq --arg key "$array_key" '.[$key] // []')
    local batch_count
    batch_count=$(echo "$batch" | jq 'length')

    all_results=$(echo "$all_results" "$batch" | jq -s '.[0] + .[1]')

    # Check if there's a next page
    local next_page
    next_page=$(echo "$response" | jq '.next_page // null')

    if [ "$next_page" = "null" ] || [ "$batch_count" -lt "$per_page" ]; then
      break
    fi

    page=$((page + 1))
  done

  echo "$all_results"
}
