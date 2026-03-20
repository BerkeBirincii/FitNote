### File: ./FitnessTracker/ViewModels/WorkoutCreationViewModel.swift
**Syntax errors:** None
**Logic errors:** Line 55: `saveWorkout()` returns `false` when `editor` is `nil` or `editor.normalizedDraft()` returns `nil`, but it does not update `errorMessage`, so this failure path is silent and can leave the UI with no current error state. Line 73: The catch path assigns `errorMessage`, but the success path returns at Line 71 without clearing it, so a previous save failure message can remain visible after a later successful save.
**SwiftUI violations:** None
**SwiftData issues:** None
**Summary:** The file appears syntactically valid based on the visible code, and I do not see a file-local compilation issue. The main problems are state-management bugs in `saveWorkout()`: one silent failure path and one stale-error path that can produce incorrect UI feedback.
