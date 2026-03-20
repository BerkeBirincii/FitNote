# Handoff for ./FitnessTracker/Views/Shared/TagBadgeView.swift (lines 1-161)
## Symbols, types, and state variables
- Line 3: `typealias MuscleGroup = WorkoutType`.
- Line 5: `MuscleIcon` is a `View` that renders a muscle-group icon from one base silhouette plus optional highlight paths.
- Line 6: Stored property `group: MuscleGroup`.
- Line 7: Stored property `size: CGFloat = 60`.
- Line 9: Private stored property `designSize: CGFloat = 60`.
- Line 10: Private stored property `baseFill = Color(uiColor: .systemGray5)`.
- Line 11: Private stored property `baseStroke = Color(uiColor: .systemGray3)`.
- Line 12: Private stored property `accent = Color.accentColor`.
- Line 14: `body` uses `GeometryReader` to derive a local `frame`, compute `lineWidth`, build `basePaths` and `highlightPaths`, and render each path with fill and stroke inside a fixed `60x60`-default frame.
- Line 41: `basePaths(in:) -> [Path]` switches on `group` and selects `frontTorso`, `backTorso`, `legsSilhouette`, `upperTorsoWithArms`, or `flexedArm`.
- Line 56: `highlightPaths(in:) -> [Path]` switches on `group` and selects chest, lat, thigh, trapezius, deltoid, bicep, or abs highlight paths.
- Line 75: `point(_:_:in:) -> CGPoint` maps design-space coordinates into the current frame.
- Line 82: `rect(_:_:_:_:in:) -> CGRect` maps a design-space rectangle into the current frame.
- Line 91: `scaled(_:in:) -> CGFloat` scales a scalar value by the smaller frame dimension.
- Line 95: `roundedRectPath(_:_:_:_:cornerRadius:in:) -> Path` builds a rounded rectangle in scaled coordinates.
- Line 107: `frontTorso(in:) -> Path` defines the front torso silhouette.
- Line 126: `backTorso(in:) -> Path` defines the back torso silhouette.
- Line 145: `legsSilhouette(in:) -> Path` defines the legs silhouette.
- Line 1-161: No SwiftUI state wrappers such as `@State`, `@Binding`, `@ObservedObject`, `@Environment`, or SwiftData property wrappers appear in the reviewed range.
## Preliminary findings
### Syntax errors
None
### Logic errors
None
### SwiftUI violations
None
### SwiftData issues
None
## Unresolved patterns for second-half reviewer
- Line 49: `upperTorsoWithArms(in:)` is referenced in `basePaths(in:)` but not defined within lines 1-161; verify its later implementation matches the same coordinate-scaling scheme used by the visible path builders.
- Line 52: `flexedArm(in:)` is referenced in `basePaths(in:)` but not defined within lines 1-161; verify its later implementation matches the same coordinate-scaling scheme used by the visible path builders.
- Line 59: `chestHighlights(in:)` is referenced in `highlightPaths(in:)` but not defined within lines 1-161; verify it returns valid highlight paths for the visible `ForEach` rendering logic.
- Line 61: `latHighlights(in:)` is referenced in `highlightPaths(in:)` but not defined within lines 1-161; verify it returns valid highlight paths for the visible `ForEach` rendering logic.
- Line 65: `trapeziusHighlight(in:)` is referenced in `highlightPaths(in:)` but not defined within lines 1-161; verify it returns a valid highlight path for the visible `ForEach` rendering logic.
- Line 67: `deltoidHighlights(in:)` is referenced in `highlightPaths(in:)` but not defined within lines 1-161; verify it returns valid highlight paths for the visible `ForEach` rendering logic.
- Line 69: `bicepHighlight(in:)` is referenced in `highlightPaths(in:)` but not defined within lines 1-161; verify it returns a valid highlight path for the visible `ForEach` rendering logic.
- Line 71: `absHighlights(in:)` is referenced in `highlightPaths(in:)` but not defined within lines 1-161; verify it returns valid highlight paths for the visible `ForEach` rendering logic.
