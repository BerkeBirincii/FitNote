### File: ./FitnessTracker/App/AppRootView.swift
**Syntax errors:** None
**Logic errors:**
- Line 66: `.fullScreenCover` is controlled by `isCreationPresented`, but Lines 72-80 only render content when `selectedCreationDate` is non-`nil`. If those two states diverge, this presents an empty full-screen cover.
- Line 68: `try? await homeViewModel.refresh()` silently discards refresh failures here and again on Lines 76, 84, and 91, which can leave the home and analytics state stale with no recovery path or user feedback.
**SwiftUI violations:**
- Line 35: The `create` tab is implemented as `Color.clear`, and Lines 58-63 rely on `.onChange` to immediately roll selection back. Using a real `TabView` destination as an action trigger is brittle and can momentarily navigate to blank content.
- Line 38: Each `.tabItem` here and again on Lines 46 and 54 uses only `Image` with no text label, which weakens tab semantics and accessibility for VoiceOver and system UI.
**SwiftData issues:** None
**Summary:** This file is compact and likely compiles, but it contains a concrete presentation-state bug and a couple of brittle SwiftUI tab patterns. The main user-visible risk is a blank creation flow if the presentation boolean and selected date ever get out of sync.
