#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/_harvest_common.sh"

harvest_get "${HARVEST_API_BASE}/company" | jq '.'
