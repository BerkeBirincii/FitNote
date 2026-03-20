### File: ./FitnessTracker/ViewModels/WorkoutDetailViewModel.swift
**Syntax errors:** None
**Logic errors:** Line 27: `workout.type ?? .push` silently substitutes `.push` when the stored workout has no type. Because `saveChanges()` persists the edited draft back to `workout` on Line 51, entering edit mode and saving can change a previously `nil` type to `.push` even if the user did not intend to modify that field.
**SwiftUI violations:** None
**SwiftData issues:** None
**Summary:** The file is syntactically sound in isolation and its local state transitions are straightforward. The main file-proven risk is silent data mutation during edit/save when `workout.type` is `nil`, because the view model injects `.push` as a fallback before persisting changes.
