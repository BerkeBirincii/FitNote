### File: ./FitnessTracker/Services/WorkoutStore.swift
**Syntax errors:** None
**Logic errors:**
- Line 62: `insertWorkout` falls back to `0` or `1` when parsing `weightText`, `setsText`, or `repsText` fails (lines 62-64), so malformed drafts are silently persisted as valid-looking data instead of being rejected.
- Line 82: `updateWorkout` mutates the existing `Workout` and deletes its current exercises before `try modelContext.save()` (lines 82-100); if `save()` throws, the caller is left with a partially applied in-memory update unless it explicitly rolls the context back.
- Line 93: `updateWorkout` repeats the same silent fallback behavior for invalid `weightText`, `setsText`, and `repsText` inputs (lines 93-95), so bad edit data is also persisted instead of surfaced as an error.
**SwiftUI violations:** None
**SwiftData issues:** None
**Summary:** The file is syntactically sound in isolation, and nothing visible here shows a SwiftUI or SwiftData schema violation. The main risks are silent data corruption from parse fallbacks and a non-transactional update path that can leave in-memory state partially mutated on save failure.
