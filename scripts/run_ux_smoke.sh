#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVICE_NAME="${IOS_SIM_DEVICE:-iPhone 17 Pro}"
OS_VERSION="${IOS_SIM_OS:-26.0.1}"

cd "$ROOT_DIR"

echo "Generating Xcode project..."
xcodegen generate >/dev/null

echo "Running FitnessTracker UI smoke tests on ${DEVICE_NAME} (${OS_VERSION})..."
xcodebuild test \
  -scheme FitnessTracker \
  -project FitnessTracker.xcodeproj \
  -destination "platform=iOS Simulator,name=${DEVICE_NAME},OS=${OS_VERSION}" \
  -only-testing:FitnessTrackerUITests
