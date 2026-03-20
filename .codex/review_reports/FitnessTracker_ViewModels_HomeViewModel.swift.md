### File: ./FitnessTracker/ViewModels/HomeViewModel.swift
**Syntax errors:** None
**Logic errors:** Line 59: `tapDay(_:)` sets `selectedWorkout` when a workout exists, but it does not clear `selectedCreationDate` or reset `isCreationPresented`. After a prior creation flow, the view model can hold both a selected workout and an active creation-presentation state at the same time. Line 69: `tapFAB()` has the same state inconsistency when today's workout already exists; it assigns `selectedWorkout` without clearing prior creation state.
**SwiftUI violations:** None
**SwiftData issues:** None
**Summary:** The file is syntactically valid and does not show a provable SwiftUI or SwiftData issue in isolation. The main risk is inconsistent view-model state in the tap handlers, where selecting an existing workout can leave stale creation-flow state behind and cause incorrect presentation behavior.
