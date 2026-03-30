#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ROOT_DIR="$(cd "$PLUGIN_ROOT/../.." && pwd)"
ACTIVE_RUN_FILE="$ROOT_DIR/.codex-artifacts/ui-proof/active-run.env"

if [[ ! -f "$ACTIVE_RUN_FILE" ]]; then
  exit 0
fi

# shellcheck disable=SC1090
source "$ACTIVE_RUN_FILE"

AFTER_IMAGE="$RUN_DIR/after.png"
if [[ -f "$AFTER_IMAGE" ]]; then
  exit 0
fi

echo "[ui-proof] Active baseline detected for '$SCENARIO'. After the UI edit, run ./plugins/fitnesstracker-ui-proof/scripts/capture_ui_state.sh after $SCENARIO and show the generated PNG paths in chat."
