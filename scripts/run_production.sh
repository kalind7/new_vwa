#!/usr/bin/env bash
# Run VWA against production API (https://bikewash.kalindkoirala.com.np/api/v1/).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVICE_ID="${1:-}"

echo "==> API: https://bikewash.kalindkoirala.com.np/api/v1/"
echo ""

cd "${ROOT}"

if [[ -n "${DEVICE_ID}" ]]; then
  exec flutter run -d "${DEVICE_ID}"
fi

exec flutter run
