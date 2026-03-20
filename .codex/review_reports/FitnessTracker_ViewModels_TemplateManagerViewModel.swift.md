### File: ./FitnessTracker/ViewModels/TemplateManagerViewModel.swift
**Syntax errors:**
- Line 46: `drafts.remove(atOffsets: offsets)` does not compile with the file's current imports. `remove(atOffsets:)` is provided by SwiftUI collection helpers, but this file imports only `Foundation`, `Observation`, and `SwiftData`.
- Line 51: `drafts.move(fromOffsets: source, toOffset: destination)` has the same issue; `move(fromOffsets:toOffset:)` is not available under the current imports, so the file fails to compile as written.
**Logic errors:**
- Line 161: `save()` calls `load()`, but line 162 immediately resets `errorMessage` to `nil`. If `load()` fails and sets `errorMessage` in its own `catch` block, that failure is silently discarded and the UI can report success with stale state.
- Line 172: `resetToDefault()` repeats the same pattern by calling `load()` and then clearing `errorMessage` on line 173, which hides any reload failure after the reset operation.
**SwiftUI violations:** None
**SwiftData issues:** None
**Summary:** This file has one compile blocker: it uses `remove(atOffsets:)` and `move(fromOffsets:toOffset:)` without importing the module that provides those helpers. It also hides post-save and post-reset reload failures by clearing `errorMessage` immediately after `load()`, which can leave the UI showing a success path even when refreshing the persisted template state failed.
