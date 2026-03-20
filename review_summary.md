# Review Summary

Total issues: 60

- 🔴 Critical: 12
- 🟠 Major: 34
- 🟡 Minor: 14

## 🔴 Critical (12)
- ./.codex/DerivedData/Build/Intermediates.noindex/FitnessTracker.build/Debug-iphonesimulator/FitnessTracker.build/DerivedSources/GeneratedAssetSymbols.swift line 16 (Syntax errors): DeveloperToolsSupport extensions are compiled outside the existing canImport guard, so builds without that module fail to compile.
- ./FitnessTrackerTests/DateAndFormattingTests.swift line 7 (Logic errors): Several tests force-unwrap `Calendar.date(from:)`, so calendar failures crash the test process instead of producing XCTest failures.
- ./FitnessTrackerTests/WorkoutDeletionTests.swift line 37 (Logic errors): The test force-unwraps `date(byAdding:)`, so calendar failure crashes the process.
- ./FitnessTracker/Models/WorkoutTemplate.swift line 7 (SwiftData issues): The persisted `workoutType` string can contain values that do not round-trip to `WorkoutType`, leaving stored models in an invalid state.
- ./FitnessTracker/Preview Content/PreviewData.swift line 11 (Logic errors): Preview container creation uses `try!`, so setup failure crashes immediately.
- ./FitnessTracker/Services/WorkoutStore.swift line 62 (Logic errors): Invalid numeric draft values fall back to `0` or `1` and are silently persisted as real workout data.
- ./FitnessTracker/Services/WorkoutStore.swift line 82 (Logic errors): The update path mutates the existing workout before save succeeds, leaving partially applied in-memory state on save failure.
- ./FitnessTracker/Services/WorkoutStore.swift line 93 (Logic errors): Bad edit input is also silently persisted through numeric fallbacks during workout updates.
- ./FitnessTracker/ViewModels/TemplateManagerViewModel.swift line 46 (Syntax errors): `remove(atOffsets:)` is unavailable with the file’s current imports, so the file does not compile.
- ./FitnessTracker/ViewModels/TemplateManagerViewModel.swift line 51 (Syntax errors): `move(fromOffsets:toOffset:)` is also unavailable with the current imports, so the file fails to compile.
- ./FitnessTracker/ViewModels/WorkoutDetailViewModel.swift line 27 (Logic errors): Editing a workout with no stored type silently substitutes `.push`, so saving can mutate persisted data unintentionally.
- ./FitnessTracker/Views/Shared/MuscleIconView.swift line 11 (Logic errors): The string-based WebKit preference KVC call can raise an Objective-C exception while constructing the view.

## 🟠 Major (34)
- ./FitnessTrackerTests/AnalyticsViewModelTests.swift line 12 (Logic errors): The test assumes yesterday is always in the same current period as today, which breaks on period boundaries.
- ./FitnessTrackerTests/AnalyticsViewModelTests.swift line 75 (Logic errors): The assertion recomputes `Date()` during verification, making the test flaky across midnight.
- ./FitnessTrackerTests/DateAndFormattingTests.swift line 26 (Logic errors): The weekday assertion depends on shared calendar configuration and can fail in different environments.
- ./FitnessTracker/App/AppRootView.swift line 66 (Logic errors): The full-screen cover can present with no content if `isCreationPresented` and `selectedCreationDate` get out of sync.
- ./FitnessTracker/App/AppRootView.swift line 68 (Logic errors): Refresh failures are silently discarded, which leaves stale home or analytics state with no recovery path.
- ./FitnessTracker/Models/ComparisonModels.swift line 14 (Logic errors): Synthesized `Hashable` includes the generated UUID, so logically identical comparisons never compare equal.
- ./FitnessTracker/Models/WorkoutTemplate.swift line 10 (Logic errors): `updatedAt` is initialized once and never refreshed after later mutations.
- ./FitnessTracker/Preview Content/PreviewData.swift line 14 (Logic errors): Template seeding errors are suppressed, so preview data can be incomplete with no signal.
- ./FitnessTracker/Preview Content/PreviewData.swift line 16 (SwiftData issues): Saving the preview context suppresses SwiftData errors, which hides persistence failures and unexpected preview state.
- ./FitnessTracker/Services/TemplatePersistenceService.swift line 84 (SwiftData issues): Duplicate template cleanup can be left unsaved on read-oriented code paths.
- ./FitnessTracker/Utilities/DateHelpers.swift line 106 (Logic errors): Month navigation uses the raw reference date, so repeated navigation drifts on end-of-month dates.
- ./FitnessTracker/Utilities/DateHelpers.swift line 58 (Logic errors): `monthDays(for:workoutDates:)` compares normalized cells against raw workout dates, so dates with time components can be missed.
- ./FitnessTracker/Utilities/FormatHelpers.swift line 20 (Logic errors): `parsePositiveInt` accepts negative integers even though its contract says positive.
- ./FitnessTracker/ViewModels/AnalyticsViewModel.swift line 56 (Logic errors): `reload()` leaves a previous `errorMessage` visible even after later successful fetches.
- ./FitnessTracker/ViewModels/AnalyticsViewModel.swift line 60 (Logic errors): Failed reloads leave old cards and `hasAnyWorkoutData` in place, exposing stale analytics.
- ./FitnessTracker/ViewModels/AnalyticsViewModel.swift line 68 (SwiftUI violations): Period changes launch uncancelled tasks, so rapid navigation can overlap reloads and briefly show stale state.
- ./FitnessTracker/ViewModels/HomeViewModel.swift line 59 (Logic errors): Selecting an existing workout can leave prior creation state active because related presentation fields are not cleared consistently.
- ./FitnessTracker/ViewModels/TemplateManagerViewModel.swift line 161 (Logic errors): `save()` clears `errorMessage` after calling `load()`, which hides reload failures and can report success with stale state.
- ./FitnessTracker/ViewModels/TemplateManagerViewModel.swift line 172 (Logic errors): `resetToDefault()` repeats the same error-clearing pattern and can hide reload failure after reset.
- ./FitnessTracker/ViewModels/WorkoutCreationViewModel.swift line 55 (Logic errors): The early `saveWorkout()` failure path returns `false` without setting `errorMessage`, so the UI gets a silent failure.
- ./FitnessTracker/ViewModels/WorkoutCreationViewModel.swift line 73 (Logic errors): A previous save error can remain visible after a later successful save because success does not clear `errorMessage`.
- ./FitnessTracker/ViewModels/WorkoutEditorState.swift line 34 (Logic errors): Initialization suppresses supporting-data load errors, making failure indistinguishable from an empty suggestion source.
- ./FitnessTracker/Views/Analytics/ExerciseStatRowView.swift line 45 (Logic errors): Delta coloring is inferred from formatted display text, so formatting or localization changes can assign the wrong color.
- ./FitnessTracker/Views/Shared/ExerciseNameTextField.swift line 25 (Logic errors): Duplicate suggestion strings reuse the same SwiftUI identity, which can produce unstable row updates.
- ./FitnessTracker/Views/Shared/MuscleIconView.swift line 28 (Logic errors): If the SVG resource is missing, the view silently renders nothing with no fallback.
- ./FitnessTracker/Views/Shared/MuscleIconView.swift line 36 (Logic errors): If the SVG file cannot be read, the view again renders nothing with no fallback or error handling.
- ./FitnessTracker/Views/WorkoutCreation/ComparisonSummaryView.swift line 9 (Logic errors): An empty comparisons array is treated as “all new”, so the view shows the first-session empty state when there are no items.
- ./FitnessTracker/Views/WorkoutCreation/ExerciseDeltaRow.swift line 6 (Logic errors): The arrow direction only considers `weightDelta`, so reps-only changes can show the wrong leading icon.
- ./FitnessTracker/Views/WorkoutCreation/ExerciseWeightField.swift line 66 (Logic errors): Temporarily unparseable weight input is collapsed to `0`, which discards in-progress numeric edits and can trigger bad validation state.
- ./FitnessTracker/Views/WorkoutCreation/ExerciseWeightField.swift line 113 (Logic errors): The count field presents a numeric keyboard but does not sanitize or validate pasted or hardware-keyboard input.
- ./FitnessTracker/Views/WorkoutCreation/WorkoutCreationFlowView.swift line 32 (Logic errors): The editor destination can resolve to a blank screen when `viewModel.editor` is missing.
- ./FitnessTracker/Views/WorkoutCreation/WorkoutCreationFlowView.swift line 42 (Logic errors): The preview destination has the same blank-screen failure mode when the editor is absent.
- ./FitnessTracker/Views/WorkoutCreation/WorkoutDeltaView.swift line 133 (Logic errors): Improvement and regression counts ignore reps-only changes because they only inspect `weightDelta`.
- ./FitnessTracker/Views/WorkoutCreation/WorkoutDeltaView.swift line 8 (SwiftUI violations): Row IDs are derived only from exercise name, so duplicate names can cause incorrect SwiftUI row updates.

## 🟡 Minor (14)
- ./FitnessTracker/App/AppRootView.swift line 35 (SwiftUI violations): The create tab uses a blank `Color.clear` destination as an action trigger, which is a brittle TabView pattern.
- ./FitnessTracker/App/AppRootView.swift line 38 (SwiftUI violations): Tab items use images without text labels, weakening tab accessibility and semantics.
- ./FitnessTracker/Models/ComparisonModels.swift line 14 (SwiftUI violations): The row identity is a fresh UUID instead of stable comparison data, causing avoidable SwiftUI row churn.
- ./FitnessTracker/Utilities/Strings.swift line 82 (Logic errors): Two validation strings describe conflicting rules for whether weight `0` is allowed.
- ./FitnessTracker/ViewModels/WorkoutEditorState.swift line 106 (Logic errors): Correcting a weight through the string update path does not clear the visible weight error state.
- ./FitnessTracker/Views/Analytics/AnalyticsView.swift line 32 (SwiftUI violations): The previous and next period buttons are image-only and have no explicit accessibility labels.
- ./FitnessTracker/Views/Home/DayDetailPopupView.swift line 76 (Logic errors): A replacement toast message can be cleared too early because the dismiss task is tied to the old message lifecycle.
- ./FitnessTracker/Views/Home/DayDetailPopupView.swift line 76 (SwiftUI violations): The toast task is not keyed to the current message, making UI timing depend on view reuse.
- ./FitnessTracker/Views/Home/HomeView.swift line 45 (SwiftUI violations): The workout card uses `.onTapGesture` on a plain container instead of a standard control.
- ./FitnessTracker/Views/Shared/MuscleIconView.swift line 23 (SwiftUI violations): Every SwiftUI update reloads the entire `WKWebView`, causing unnecessary work and possible flicker.
- ./FitnessTracker/Views/Templates/TemplateEditorView.swift line 189 (Logic errors): Replacement toast messages can lose their full 2-second lifetime because the dismiss task is not restarted per message.
- ./FitnessTracker/Views/WorkoutCreation/DeltaArrowIcon.swift line 11 (SwiftUI violations): The delta status icon has no explicit accessibility handling.
- ./FitnessTracker/Views/WorkoutCreation/ExerciseDeltaRow.swift line 15 (SwiftUI violations): Several fixed system font sizes bypass Dynamic Type scaling.
- ./FitnessTracker/Views/WorkoutCreation/WorkoutTypeSelectionView.swift line 37 (SwiftUI violations): The workout type card uses `.onTapGesture` instead of a control with button semantics.
