# Handoff for ./FitnessTracker/ViewModels/WorkoutEditorState.swift (lines 1-193)
## Symbols, types, and state variables
- `WorkoutEditorState` is an `@MainActor`, `@Observable` final class (Lines 5-7).
- Stored dependencies: `workoutStore` and `templateService` (Lines 8-9).
- Mutable observed state in this slice: `draft`, `excludedWorkoutID`, `suggestionPool`, and `isBusy` (Lines 11-14).
- Private validation and UI state in this slice: `blurredNumericFields`, `hasAttemptedSubmit`, `visibleWeightErrorIDs`, `visibleSetsErrorIDs`, `visibleRepsErrorIDs`, `firstInvalidExerciseID`, `shakingWeightExerciseID`, `shakingSetsExerciseID`, `shakingRepsExerciseID`, `weightShakeRevision`, `setsShakeRevision`, and `repsShakeRevision` (Lines 15-26).
- The initializer constructs `WorkoutStore` and `TemplatePersistenceService` from `ModelContext`, assigns the incoming draft and exclusion ID, normalizes orders, and suppresses any `refreshSupportingData()` error with `try?` (Lines 28-35).
- Computed properties in scope: `dateRange`, `dateValidationMessage`, `workoutValidationMessage`, and `isValid` (Lines 37-66).
- Data refresh API in scope: `refreshSupportingData()` unions canonical, stored, and template exercise names into a sorted `suggestionPool` (Lines 68-75).
- Draft mutation APIs in scope: `setDate`, `addExercise`, `deleteExercises`, `moveExercises`, `updateExerciseName`, `commitExerciseName`, `updateWeight` (string and `Double` overloads), `weightValue`, `updateSets`, `updateReps`, and `markNumericFieldBlurred` (Lines 77-154).
- Submission and error-display APIs in scope: `prepareForSubmit`, `shouldShowWeightError`, `shouldShowSetsError`, `shouldShowRepsError`, `weightShakeTrigger`, `setsShakeTrigger`, and the opening of `repsShakeTrigger` (Lines 156-193).
## Preliminary findings
### Syntax errors
None
### Logic errors
- Line 34: `try? refreshSupportingData()` suppresses any thrown error during initialization. In the visible code, a failure to load stored or template exercise names becomes indistinguishable from an actually empty suggestion source, because no error state is surfaced and `suggestionPool` simply stays at its default or partially refreshed value.
- Line 106: `updateWeight(at:value: String)` only assigns `weightText`. Unlike `updateSets` (Lines 128-137), `updateReps` (Lines 139-148), and the `Double` overload of `updateWeight` (Lines 116-126), this path never removes the exercise ID from `visibleWeightErrorIDs`. Within the visible code, once `prepareForSubmit()` marks a weight invalid (Line 158), correcting that weight through the string-based update path cannot clear the visible weight error state.
### SwiftUI violations
None
### SwiftData issues
None
## Unresolved patterns for second-half reviewer
- `blurredNumericFields` and `hasAttemptedSubmit` are written in this slice (Lines 150-157) but not read here; verify later methods actually consume them and that they are not dead state.
- `firstInvalidExerciseID`, the three shaking target IDs, and the three shake revision counters are only partially exercised here; confirm the remainder of the file clears and advances them consistently after edits and submissions.
- This range references in-file helpers whose implementations are outside the assigned boundary: `normalizeOrders()`, `rawValidation(for:)`, `invalidWeightExerciseIDs()`, `invalidSetsExerciseIDs()`, `invalidRepsExerciseIDs()`, `firstInvalidExerciseIDForSubmit()`, and `clearShakeTargets()`. The second-half review should verify those helpers preserve the assumptions made by `isValid` and `prepareForSubmit`.
- Line 191: `repsShakeTrigger(at:)` is truncated by the review boundary. Confirm the remainder mirrors the visible `weightShakeTrigger` and `setsShakeTrigger` behavior and does not add side effects after line 193.
