### File: ./FitnessTracker/ViewModels/AnalyticsViewModel.swift
**Syntax errors:** None
**Logic errors:**
- Line 56: `reload()` never clears `errorMessage` on entry or after a successful fetch, so a previous failure can remain visible even when later reloads succeed.
- Line 60: The `catch` branch only updates `errorMessage`; it leaves `cards` and `hasAnyWorkoutData` unchanged, which can expose stale analytics from an older period after a failed reload.
**SwiftUI violations:**
- Line 68: `selectPeriod(_:)` launches an unstructured `Task` for `reload()`. The same uncancelled pattern is repeated at Line 73 and Line 79, so rapid user navigation can queue overlapping reloads and transiently surface stale state in an `@Observable` model.
**SwiftData issues:** None
**Summary:** The file is syntactically sound, and the visible aggregation code does not show a direct SwiftData model mismatch on its own. The main risks are stale observable state after reload failures and uncancelled reload tasks, both of which can make the UI present outdated analytics or redundant refresh work.
