### File: ./FitnessTracker/Views/Analytics/ExerciseStatRowView.swift
**Syntax errors:** None
**Logic errors:** - Line 45: `deltaColor` treats `"—"` as the only no-data sentinel, and Lines 48-53 infer positive/negative state by scanning `stat.previousPeriodText` for `"+"` and `"-"`. Because this logic depends on formatted display text instead of underlying state, a formatting change such as a different dash/minus glyph or localized presentation can silently assign the wrong color.
**SwiftUI violations:** None
**SwiftData issues:** None
**Summary:** This file is syntactically valid in isolation and the view structure is straightforward. The main risk is that badge coloring depends on parsing a presentation string, which is brittle and can drift from the actual analytics state without any compiler or runtime guard.
