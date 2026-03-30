---
name: ui-proof-capture
description: Use when implementing FitnessTracker UI changes and you need before/after screenshots rendered back into chat.
---

# UI Proof Capture

Use this workflow whenever the user asks for a visible UI change in FitnessTracker and you want to show the old and new state directly in chat.

## Goal

Capture a baseline screenshot before changing the relevant screen, make the UI change, capture the updated screen, then paste both absolute image paths into chat using Markdown image tags.

## Supported scenarios

- `home`
- `templates`
- `analytics`
- `creation-mode`
- `workout-editor`

## Workflow

1. Pick the closest scenario to the UI surface you will change.
2. Before editing, capture the baseline:
   - `./plugins/fitnesstracker-ui-proof/scripts/capture_ui_state.sh before <scenario>`
3. Make the UI change.
4. Capture the updated state:
   - `./plugins/fitnesstracker-ui-proof/scripts/capture_ui_state.sh after <scenario>`
5. Read the printed `chat-snippet.md` path and include those same image paths in your chat response:
   - `![before](/absolute/path/to/before.png)`
   - `![after](/absolute/path/to/after.png)`

## Notes

- The script writes artifacts under `.codex-artifacts/ui-proof/<run-id>/<scenario>/`.
- The script automatically runs `xcodegen generate` when `project.yml` exists so stale Xcode project files do not block the screenshot flow.
- If the screen you need is not covered, extend `CaptureScenario` in `FitnessTrackerUITests/FitnessTrackerUITests.swift` before using the plugin for that surface.
