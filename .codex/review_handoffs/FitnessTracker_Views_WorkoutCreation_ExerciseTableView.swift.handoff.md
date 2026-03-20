# Handoff for ./FitnessTracker/Views/WorkoutCreation/ExerciseTableView.swift (lines 1-160)
## Symbols, types, and state variables
- Line 5: `ExerciseTableView` is a SwiftUI `View`.
- Line 6: `editor` is an `@Bindable` `WorkoutEditorState`; within this range it supplies `draft`, validation messages, busy state, and mutation methods used by the UI.
- Line 7: `actionTitle` is a `String` used directly in the primary action card and indirectly in `primaryActionSubtitle`.
- Line 8: `action` is a `() -> Void` closure invoked on the success path in `handleSubmit(with:)` at Lines 128-130.
- Line 10: `editMode` is local `@State`, initialized to `.inactive`, injected into the environment at Line 100, and toggled from the toolbar at Lines 102-109.
- Lines 12-21: `primaryActionSubtitle` is a computed `String` derived from `actionTitle`.
- Lines 121-146: `handleSubmit(with:)` dismisses the keyboard, calls `editor.prepareForSubmit()`, conditionally invokes `action()`, then scrolls to and shakes `editor.firstInvalidExerciseID`.

## Preliminary findings
### Syntax errors
None

### Logic errors
None confirmed from Lines 1-160.

### SwiftUI violations
None confirmed from Lines 1-160.

### SwiftData issues
None. No SwiftData API usage is visible in Lines 1-160.

## Unresolved patterns for second-half reviewer
- Line 149 starts `WorkoutTypeFocusCard`, and the assigned range ends mid-body at Line 160. The remainder of that view still needs syntax and layout/modifier review.
- Line 121 introduces the only file-local helper method visible in this range. Confirm the second half does not add later state changes or submission paths that materially alter `handleSubmit(with:)` behavior.
