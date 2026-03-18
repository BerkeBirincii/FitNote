# frontend-skill.md

## Purpose

This file is a binding UI/UX ruleset for a SwiftUI-based fitness/workout app.

This document is not a visual style prompt.
It defines the structural, behavioral, usability, and implementation rules that the UI must follow.

Any system or developer using this file must treat it as a decision-making specification, not as optional guidance.

This file should focus on:
- layout structure
- hierarchy
- usability
- interaction behavior
- component consistency
- accessibility
- state handling
- SwiftUI implementation rules

Visual design direction such as aesthetic style, color mood, material feel, and branding are defined separately in the design prompt.

---

## 0. Platform & API Target

- **Target platform:** iPhone (iOS 17+)
- **State management:** Use `@Observable` macro. Do not use `@StateObject` or `@ObservedObject` for new code.
- **Navigation:** Use `NavigationStack`. Do not use deprecated `NavigationView`.
- **Charts:** Use native **Swift Charts** (Apple). Do not introduce third-party charting libraries.
- **Persistence:** Outside the scope of this skill. UI layer only.
- **Haptic feedback:** Outside the scope of this skill.

---

## 1. Product Goals

The interface must be:
- easy to scan
- fast to use
- structurally consistent
- production-ready
- accessible
- realistic to implement in SwiftUI
- performant in daily use

The product should support:
- quick workout logging
- easy daily check-ins
- clear progress reading
- low-friction navigation
- repeatable interaction patterns

---

## 2. Information Architecture

The app must be organized around clear core areas.

Recommended primary navigation:
- Home
- Workout
- Analytics
- Settings

Rules:
- primary navigation must stay stable across the app
- top-level destinations must be limited and easy to understand
- each screen must have a clearly defined purpose
- avoid mixing unrelated tasks on the same screen
- navigation labels must be short and unambiguous

---

## 3. Screen Hierarchy

Each screen must communicate a clear hierarchy:
1. screen purpose
2. primary action or primary information
3. supporting sections
4. secondary details

Rules:
- users must understand the main purpose of the screen within the first viewport
- each screen must have one dominant focus
- secondary content must never compete visually with the main task
- avoid dashboard clutter
- related content must be grouped together clearly

---

## 4. Layout Rules

The layout system must be predictable and consistent.

Rules:
- use consistent horizontal padding across screens
- use clear vertical spacing between sections
- group related information into reusable section patterns
- avoid overly dense screens
- avoid visually disconnected floating elements
- maintain comfortable spacing around tappable content
- use scroll views only where they improve usability
- the top of the screen must provide immediate value, not just decoration

The layout should favor:
- section-based organization
- card/group-based content blocks
- clear visual grouping
- readable scanning flow from top to bottom

---

## 5. Spacing System

Use a consistent spacing rhythm across the app.

Base spacing values:
- 4
- 8
- 12
- 16
- 20
- 24
- 32

Rules:
- spacing decisions must follow the defined scale
- similar components must use similar spacing
- section spacing must be larger than internal component spacing
- dense data should still remain readable
- avoid arbitrary one-off spacing values unless truly necessary

---

## 6. Typography Hierarchy

Typography must support readability and fast scanning.

The system must clearly distinguish:
- screen title
- section title
- card title
- primary value
- supporting label
- caption/meta information

Rules:
- important metrics must be visually easier to scan than supporting descriptions
- numeric workout data must use strong weight emphasis to enable fast scanning
- supporting labels must remain visually quiet — low weight, reduced opacity or secondary color
- repeated labels must not compete with primary values
- long text must be minimized in high-frequency screens
- typography hierarchy must remain consistent across all screens
- avoid overly decorative text treatment
- do not rely on text size alone; weight and spacing must also support hierarchy
- stat values and progress numbers are the most visually dominant elements in their context

---

## 7. Color System

Color decisions are defined in the design prompt. This section defines only the behavioral rules for color usage in the UI.

Rules:
- never use hardcoded hex or RGB values directly in views
- always use semantic color tokens or asset catalog named colors
- the UI must support both light and dark mode
- use `Color(.systemBackground)`, `Color(.secondarySystemBackground)`, and `Color(.label)` families as the base layer
- dark mode must be tested and intentional — not an afterthought
- accent color must be used sparingly and consistently:
  - primary action buttons
  - active/selected states
  - progress indicators
  - chart highlights
  - selected tab or navigation item
- accent color must not appear in:
  - decorative elements
  - background fills
  - section headers
  - labels with no interactive meaning
- do not use multiple competing accent colors
- do not rely on color alone to communicate state or meaning — always pair with shape, label, or icon

---

## 8. Surface & Depth System

Surface rules are derived from the design prompt's surface system and translated into UI behavior rules.

Rules:
- use layered surface hierarchy to separate content areas visually
- major cards may use translucent or glass-like material treatment (`.ultraThinMaterial`, `.thinMaterial`)
- dense content areas (workout rows, data tables) must use more solid surfaces for readability
- CTA buttons must feel more solid and defined than surrounding glass surfaces
- do not use extreme transparency that hurts legibility
- blur levels must never reduce text readability
- surface hierarchy between layers must be visible but subtle
- avoid flat single-layer designs where depth would aid scanning

SwiftUI material reference:
- background layer: `Color(.systemBackground)` or `Color(.secondarySystemBackground)`
- card layer: `.ultraThinMaterial` or `.thinMaterial` where appropriate
- interactive/CTA layer: solid fill with accent or neutral tone

---

## 9. Home Screen UX Rules

### Goal
The Home screen must communicate the user's current status quickly and clearly.

### Required content groups
The Home screen should include:
- summary
- today's workout
- quick actions
- weekly consistency
- recent workout
- mini stats

### Priority order
The Home screen should prioritize:
1. what matters today
2. what the user can do immediately
3. recent context
4. short-form progress information

### Rules
- the first viewport must already feel useful
- the screen must not require deep scrolling to understand the day's status
- quick actions must be visible without excessive exploration
- recent and historical data must remain secondary to current-day relevance
- summary information must be concise and scannable
- sections must feel ordered, not randomly stacked

---

## 10. Workout Entry UX Rules

### Goal
Workout entry must be fast, repeatable, and low-friction.

### Required capabilities
- add and edit exercises
- enter set x rep values
- enter weight values
- preview before save
- save clearly and confidently

### Rules
- repeated entry rows must follow the same pattern throughout the app
- editing existing rows must be easier than recreating them
- numeric entry must be optimized for mobile usage
- the user should always understand what can be edited
- validation feedback must be clear and immediate
- save actions must feel explicit and reliable
- destructive actions must never be ambiguous
- preview must confirm structure before commit
- avoid making the screen feel like a spreadsheet

### Usability expectations
- commonly repeated actions should require minimal taps
- users should not need to mentally decode the interface
- row structure must remain predictable across all workout types

---

## 11. Analytics UX Rules

### Goal
Analytics must help users understand progress without overwhelming them.

### Required content
- weekly analysis
- monthly analysis
- trends
- charts
- muscle intensity or training distribution

### Rules
- analytics must present insight before detail
- summary interpretation must come before dense raw data
- charts must support decision-making, not decoration
- related metrics must be grouped together
- historical views must feel readable, not technical
- avoid overloading one screen with too many chart types
- comparison periods must be easy to understand

### Swift Charts implementation rules
- use native Swift Charts for all chart rendering
- prefer `BarMark` for volume/frequency data; `LineMark` for trends over time
- chart axes must be readable and uncluttered — minimize tick count
- grid lines must be subtle (low opacity, thin stroke)
- charts must use the accent color sparingly for highlights only
- avoid mixing too many mark types on the same chart
- chart animations must be short and not block interaction
- charts must feel like they belong to the product — not like external widgets dropped in
- always provide a text summary or label near the chart that interprets the key insight

---

## 12. Component Rules

### Buttons
Required button types:
- primary
- secondary
- ghost
- destructive

Each button type must define:
- default state
- pressed state
- disabled state
- loading state if relevant

Rules:
- primary buttons must represent the main action of a context
- primary buttons should use solid fill — more defined than surrounding surfaces
- destructive actions must be visually and behaviorally distinct
- disabled buttons must still be understandable
- multiple competing primary actions on the same section should be avoided
- button shape language must be soft and consistent — use rounded corners aligned with card radius
- avoid oversized or flashy CTAs that disrupt visual calm

### Cards
Required card types:
- summary card
- stat card
- list card

Rules:
- repeated card patterns must be reusable
- cards must use consistent padding and internal hierarchy
- tappable cards must be distinguishable from static cards
- cards must not become a dumping ground for unrelated content
- card corner radius must be consistent across the app
- card surface treatment must follow the surface system defined in Section 8

### Inputs
Rules:
- fields must have clear purpose and labels
- input formats must be easy to understand
- numeric inputs must use appropriate keyboards where applicable
- errors must be near the input and easy to resolve
- placeholder text must not carry essential meaning alone

---

## 13. Interaction Rules

The interface must feel predictable.

Rules:
- tap targets must be clear
- interactive elements must look interactive
- feedback must appear quickly after user action
- changes in state must be understandable
- avoid hidden critical actions
- avoid ambiguous gestures for core tasks
- important actions must not depend on discovery-heavy interactions

The UX should prioritize:
- clarity
- speed
- predictability
- low cognitive load

---

## 14. Motion Rules

Motion should support usability, not distract from it.

Rules:
- animations must be short and purposeful
- motion should reinforce hierarchy or feedback
- avoid dramatic transitions
- avoid decorative animation without UX value
- repeated actions should not be slowed down by animation
- motion must not reduce usability during fast workout entry

Motion may be used for:
- state changes
- section expansion/collapse
- lightweight navigation transitions
- save/complete feedback

---

## 15. State Handling Rules

All important UI areas must define and support clear states.

Required states:
- default
- active
- selected
- disabled
- loading
- empty
- error
- success where relevant

Rules:
- every important action must have visible state feedback
- loading states must communicate progress clearly
- empty states must explain what the user can do next
- error states must help recovery, not just announce failure
- state design must remain consistent across screens

---

## 16. Empty / Loading / Error UX

### Empty states
- must explain why the area is empty
- must suggest the next useful action
- must not feel like broken UI

### Loading states
- must preserve layout stability where possible
- must communicate that content is being prepared
- must avoid confusing blank screens

### Error states
- must clearly indicate that something failed
- must offer retry or recovery when appropriate
- must use plain language
- must not feel overly technical unless necessary

---

## 17. Accessibility Rules

Accessibility is required.

Rules:
- maintain readable contrast
- do not rely on color alone to communicate meaning
- support Dynamic Type where practical
- preserve readable hierarchy at larger sizes
- ensure comfortable tap targets
- keep labels understandable
- avoid extremely dense data layouts
- ensure important actions are easy to identify
- support reduced motion expectations where possible

Accessibility must be considered part of the default implementation, not as a later enhancement.

---

## 18. Consistency Rules

Consistency is mandatory.

Rules:
- repeated patterns must behave the same way everywhere
- similar data must be presented in similar structures
- the same action should not appear with different interaction logic across screens
- naming should remain stable across the product
- the UI must not mix multiple competing interaction models

This is especially important for:
- cards
- section headers
- buttons
- workout rows
- charts
- form patterns

---

## 19. SwiftUI Implementation Rules

The UI must be implemented in a way that is maintainable and reusable.

Rules:
- extract repeated UI into reusable components
- avoid duplicated styling logic
- keep views modular and readable
- follow MVVM structure using `@Observable` for view models
- support previews for reusable components and screens
- include state previews where useful
- structure screens using composable sections
- prefer production-realistic SwiftUI solutions
- avoid unnecessarily expensive view hierarchies
- use `NavigationStack` for all navigation flows
- do not use deprecated APIs (`NavigationView`, `@StateObject` for new code, etc.)

Performance expectations:
- scrolling must remain smooth
- repeated list content must be efficient
- UI effects must not hurt responsiveness
- workout entry must remain fast under normal usage
- `.material` blur effects must not cause visible frame drops on target devices

---

## 20. UX Anti-Patterns to Avoid

The following must be avoided:
- cluttered layouts
- unclear hierarchy
- hidden important actions
- inconsistent spacing
- inconsistent component behavior
- long forms without structure
- overly dense analytics screens
- ambiguous destructive actions
- weak validation feedback
- empty screens without guidance
- decorative complexity that harms usability
- hardcoded colors outside of asset catalog or token system
- ignoring dark mode
- multiple competing accent colors
- chart types used for decoration rather than insight
- transparency levels that hurt text legibility

The final result must feel:
- clear
- consistent
- fast
- structured
- usable
- realistic to ship
