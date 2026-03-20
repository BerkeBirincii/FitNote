### File: ./FitnessTracker/Services/TemplatePersistenceService.swift
**Syntax errors:** None
**Logic errors:** None
**SwiftUI violations:** None
**SwiftData issues:** Line 84: `ensureSingleTemplate(for:)` deletes duplicate `WorkoutTemplate` records from `modelContext`, but that mutation is not saved inside the method. When `quickAddDrafts(for:)` or `templateDrafts(for:)` reach this path through `hydratedTemplate(for:)`, `modelContext.save()` only runs if `template.exercises.isEmpty` (Line 50), so duplicate cleanup can remain unpersisted on these read-oriented code paths.
**Summary:** This file is syntactically sound and does not contain any SwiftUI-specific issues. The main risk is a SwiftData persistence inconsistency: duplicate templates are deleted in memory without an unconditional save, so deduplication may not persist for callers that only read drafts.
