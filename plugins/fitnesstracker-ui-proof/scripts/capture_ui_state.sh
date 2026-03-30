#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ROOT_DIR="$(cd "$PLUGIN_ROOT/../.." && pwd)"

STATE_ROOT="${UI_PROOF_STATE_ROOT:-$ROOT_DIR/.codex-artifacts/ui-proof}"
ACTIVE_RUN_FILE="$STATE_ROOT/active-run.env"
REQUEST_ROOT="/tmp/fitnesstracker-ui-proof"
REQUEST_FILE="$REQUEST_ROOT/request.env"
DEFAULT_DEVICE="${IOS_SIM_DEVICE:-iPhone 17 Pro}"
DEFAULT_OS="${IOS_SIM_OS:-26.0.1}"
SCHEME="${UI_PROOF_SCHEME:-FitnessTracker}"
PROJECT_PATH="${UI_PROOF_PROJECT:-FitnessTracker.xcodeproj}"
TEST_IDENTIFIER="${UI_PROOF_TEST_IDENTIFIER:-FitnessTrackerUITests/FitnessTrackerUITests/testPluginRequestedScenarioCapture}"

usage() {
  cat <<'EOF'
Usage:
  capture_ui_state.sh before <scenario> [--run-id <id>] [--device <name>] [--os <version>]
  capture_ui_state.sh after <scenario> [--run-id <id>] [--device <name>] [--os <version>]
  capture_ui_state.sh --list-scenarios

Supported scenarios:
  home
  templates
  analytics
  creation-mode
  workout-editor
EOF
}

list_scenarios() {
  printf '%s\n' \
    "home" \
    "templates" \
    "analytics" \
    "creation-mode" \
    "workout-editor"
}

is_supported_scenario() {
  case "$1" in
    home|templates|analytics|creation-mode|workout-editor) return 0 ;;
    *) return 1 ;;
  esac
}

read_active_run() {
  [[ -f "$ACTIVE_RUN_FILE" ]] || return 1

  bash -c 'set -euo pipefail; source "$1"; printf "%s\n%s\n%s\n%s\n" "$RUN_ID" "$SCENARIO" "$RUN_DIR" "$BEFORE_IMAGE"' _ "$ACTIVE_RUN_FILE"
}

write_active_run_file() {
  local run_id="$1"
  local scenario="$2"
  local run_dir="$3"
  local before_image="$4"

  mkdir -p "$STATE_ROOT"
  {
    printf 'RUN_ID=%q\n' "$run_id"
    printf 'SCENARIO=%q\n' "$scenario"
    printf 'RUN_DIR=%q\n' "$run_dir"
    printf 'BEFORE_IMAGE=%q\n' "$before_image"
  } > "$ACTIVE_RUN_FILE"
}

write_chat_snippet() {
  local scenario="$1"
  local before_image="$2"
  local after_image="$3"
  local snippet_path="$4"

  {
    if [[ -f "$before_image" ]]; then
      printf '![%s before](%s)\n' "$scenario" "$before_image"
    fi

    if [[ -f "$after_image" ]]; then
      printf '![%s after](%s)\n' "$scenario" "$after_image"
    fi
  } > "$snippet_path"
}

MODE="${1:-}"

if [[ "$MODE" == "--list-scenarios" ]]; then
  list_scenarios
  exit 0
fi

if [[ "$MODE" == "-h" || "$MODE" == "--help" || -z "$MODE" ]]; then
  usage
  exit 0
fi

SCENARIO="${2:-}"
if [[ -z "$SCENARIO" ]]; then
  usage >&2
  exit 1
fi

if ! is_supported_scenario "$SCENARIO"; then
  echo "Unsupported scenario: $SCENARIO" >&2
  usage >&2
  exit 1
fi

shift 2

RUN_ID=""
DEVICE_NAME="$DEFAULT_DEVICE"
OS_VERSION="$DEFAULT_OS"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --run-id)
      RUN_ID="${2:-}"
      shift 2
      ;;
    --device)
      DEVICE_NAME="${2:-}"
      shift 2
      ;;
    --os)
      OS_VERSION="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

mkdir -p "$STATE_ROOT"

if [[ "$MODE" == "before" ]]; then
  if [[ -z "$RUN_ID" ]]; then
    RUN_ID="$(date +%Y%m%d-%H%M%S)"
  fi
elif [[ "$MODE" == "after" ]]; then
  if [[ -z "$RUN_ID" ]]; then
    if ! ACTIVE_RUN_INFO="$(read_active_run)"; then
      echo "No active baseline found. Capture a before screenshot first or pass --run-id." >&2
      exit 1
    fi

    ACTIVE_RUN_ID="$(printf '%s\n' "$ACTIVE_RUN_INFO" | sed -n '1p')"
    ACTIVE_SCENARIO="$(printf '%s\n' "$ACTIVE_RUN_INFO" | sed -n '2p')"
    RUN_ID="$ACTIVE_RUN_ID"

    if [[ "$ACTIVE_SCENARIO" != "$SCENARIO" ]]; then
      echo "Active baseline is for '$ACTIVE_SCENARIO', not '$SCENARIO'. Pass the matching scenario or create a new before capture." >&2
      exit 1
    fi
  fi
else
  echo "First argument must be 'before' or 'after'." >&2
  usage >&2
  exit 1
fi

RUN_DIR="$STATE_ROOT/$RUN_ID/$SCENARIO"
BEFORE_IMAGE="$RUN_DIR/before.png"
AFTER_IMAGE="$RUN_DIR/after.png"
CHAT_SNIPPET="$RUN_DIR/chat-snippet.md"
mkdir -p "$RUN_DIR"

if [[ -f "$ROOT_DIR/project.yml" ]] && command -v xcodegen >/dev/null 2>&1; then
  (
    cd "$ROOT_DIR"
    xcodegen generate >/dev/null
  )
fi

RESULT_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/ui-proof.XXXXXX")"
RESULT_BUNDLE="$RESULT_ROOT/${MODE}-${SCENARIO}.xcresult"
ATTACHMENTS_DIR="$RESULT_ROOT/attachments"
FAILED_RESULT_BUNDLE="$RUN_DIR/${MODE}.failed.xcresult"
FAILED_ATTACHMENTS_DIR="$RUN_DIR/${MODE}-failed-attachments"

cleanup() {
  rm -f "$REQUEST_FILE"
  rm -rf "$RESULT_ROOT"
}

trap cleanup EXIT

mkdir -p "$REQUEST_ROOT"
{
  printf 'SCENARIO=%s\n' "$SCENARIO"
  printf 'SCREENSHOT_NAME=%s\n' "${MODE}-${SCENARIO}"
} > "$REQUEST_FILE"

(
  cd "$ROOT_DIR"
  UITEST_CAPTURE_SCENARIO="$SCENARIO" \
  UITEST_SCREENSHOT_NAME="${MODE}-${SCENARIO}" \
  xcodebuild test \
    -scheme "$SCHEME" \
    -project "$PROJECT_PATH" \
    -destination "platform=iOS Simulator,name=${DEVICE_NAME},OS=${OS_VERSION}" \
    -only-testing:"$TEST_IDENTIFIER" \
    -skip-testing:FitnessTrackerTests \
    -resultBundlePath "$RESULT_BUNDLE"
) || {
  echo "xcodebuild test failed while capturing '$SCENARIO' ($MODE)." >&2

  rm -rf "$FAILED_RESULT_BUNDLE"
  if [[ -d "$RESULT_BUNDLE" ]]; then
    mv "$RESULT_BUNDLE" "$FAILED_RESULT_BUNDLE"
    echo "Saved failed result bundle: $FAILED_RESULT_BUNDLE" >&2

    rm -rf "$FAILED_ATTACHMENTS_DIR"
    if xcrun xcresulttool export attachments --only-failures --path "$FAILED_RESULT_BUNDLE" --output-path "$FAILED_ATTACHMENTS_DIR" >/dev/null 2>&1; then
      echo "Exported failure attachments: $FAILED_ATTACHMENTS_DIR" >&2
    fi
  fi

  exit 1
}

xcrun xcresulttool export attachments --path "$RESULT_BUNDLE" --output-path "$ATTACHMENTS_DIR" >/dev/null

EXPORTED_IMAGE=""
while IFS= read -r image_path; do
  if [[ -z "$EXPORTED_IMAGE" ]]; then
    EXPORTED_IMAGE="$image_path"
  fi

  if [[ "$(basename "$image_path")" == "${MODE}-${SCENARIO}"* ]]; then
    EXPORTED_IMAGE="$image_path"
    break
  fi
done < <(find "$ATTACHMENTS_DIR" -type f \( -iname '*.png' -o -iname '*.jpg' \) | sort)

if [[ -z "$EXPORTED_IMAGE" ]]; then
  echo "No screenshot attachment was exported from $RESULT_BUNDLE" >&2
  exit 1
fi

if [[ "$MODE" == "before" ]]; then
  cp "$EXPORTED_IMAGE" "$BEFORE_IMAGE"
  write_active_run_file "$RUN_ID" "$SCENARIO" "$RUN_DIR" "$BEFORE_IMAGE"
else
  cp "$EXPORTED_IMAGE" "$AFTER_IMAGE"

  if ACTIVE_RUN_INFO="$(read_active_run 2>/dev/null)"; then
    ACTIVE_RUN_ID="$(printf '%s\n' "$ACTIVE_RUN_INFO" | sed -n '1p')"
    ACTIVE_SCENARIO="$(printf '%s\n' "$ACTIVE_RUN_INFO" | sed -n '2p')"

    if [[ "$ACTIVE_RUN_ID" == "$RUN_ID" && "$ACTIVE_SCENARIO" == "$SCENARIO" ]]; then
      rm -f "$ACTIVE_RUN_FILE"
    fi
  fi
fi

write_chat_snippet "$SCENARIO" "$BEFORE_IMAGE" "$AFTER_IMAGE" "$CHAT_SNIPPET"

CAPTURED_IMAGE="$BEFORE_IMAGE"
if [[ "$MODE" == "after" ]]; then
  CAPTURED_IMAGE="$AFTER_IMAGE"
fi

printf 'Captured %s screenshot: %s\n' "$MODE" "$CAPTURED_IMAGE"
printf 'Chat snippet: %s\n' "$CHAT_SNIPPET"
printf 'Markdown:\n'
cat "$CHAT_SNIPPET"
