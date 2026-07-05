#!/usr/bin/env bash
# Run VWA on USB-connected physical Android device against local bike-wash backend.
set -euo pipefail

DEVICE_ID="${1:-OJUSLVIVT4BE75JZ}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Device: ${DEVICE_ID}"
echo "==> API env: assets/env/.env.physical_device (hotspot gateway 10.42.0.1:8000)"
echo "==> Backend must be running: cd ~/workspace/bike-wash && make up"
echo ""

if ! adb devices | grep -q "${DEVICE_ID}[[:space:]]*device$"; then
  echo "ERROR: Device ${DEVICE_ID} not found. Connect USB and enable USB debugging."
  adb devices
  exit 1
fi

echo "==> Setting up USB port reverse (fallback if hotspot routing fails)..."
adb -s "${DEVICE_ID}" reverse tcp:8000 tcp:8000

echo "==> Starting Flutter on device..."
cd "${ROOT}"
exec flutter run -d "${DEVICE_ID}" \
  --dart-define=ENV_FILE=assets/env/.env.physical_device
