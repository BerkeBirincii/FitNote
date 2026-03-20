### File: ./FitnessTracker/Utilities/DateHelpers.swift
**Syntax errors:** None
**Logic errors:** Line 106 and Line 115: Monthly navigation uses `calendar.date(byAdding: .month, ...)` on the raw `referenceDate` instead of a normalized month anchor. For end-of-month dates, that date arithmetic clamps to shorter months, so repeated back/forward navigation can drift the reference day (`March 31 -> February 29 -> March 29`) instead of returning to the original point.
Line 58 and Line 66: `monthDays(for:workoutDates:)` normalizes each calendar cell to start-of-day, but it checks membership against the raw `workoutDates` set. If any workout date carries a time component, `workoutDates.contains(normalized)` will return `false` and the day will incorrectly appear to have no workout.
**SwiftUI violations:** None
**SwiftData issues:** None
**Summary:** The file is syntactically valid and mostly self-consistent, but it has two concrete date-handling risks. Monthly reference-date navigation can drift on end-of-month inputs, and workout markers depend on callers pre-normalizing every `Date` to midnight, which is brittle and can hide valid data.
