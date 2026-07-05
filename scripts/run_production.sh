#!/usr/bin/env bash
# Run VWA against production API (https://bikewash.kauwatech.com/api/v1/).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVICE_ID="${1:-}"

echo "==> API env: assets/env/.env.production"
echo "==> Target: https://bikewash.kauwatech.com/api/v1/"
echo "==> Backend must be deployed and reachable before testing."
echo ""

cd "${ROOT}"

if [[ -n "${DEVICE_ID}" ]]; then
  exec flutter run -d "${DEVICE_ID}" \
    --dart-define=ENV_FILE=assets/env/.env.production
fi

exec flutter run \
  --dart-define=ENV_FILE=assets/env/.env.production
