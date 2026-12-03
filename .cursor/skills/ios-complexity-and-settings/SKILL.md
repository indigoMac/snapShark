---
name: ios-complexity-and-settings
description: Structure iOS settings, filters, logs, and dense screens without dumping everything. Use when building Settings, filter sheets, food logs, itineraries, or any screen with many controls.
paths: "**/*.swift"
---

# iOS complexity and settings

Apply **ios-senior-ui-polish**. Dense screens fail when every row shouts. Group by **how people think**, not how the API is shaped.

## Settings

- Sections named for the user’s mental model (“Privacy”, “Practice reminders”), not the framework (“UserDefaults”, “UNUserNotificationCenter”)
- **One-line explainer** under anything that is not obvious. Footers in `Section` beat a wiki
- **Right control**: toggle for on/off, stepper for a small integer, navigation row for a child screen, menu for 3+ enums. Do not use a toggle for a three-state
- Defaults you’d set for a friend (see **ios-ux-psychology**): safety on, marketing off
- Destructive rows isolated, `.foregroundStyle(.red)`, confirm or undo

Use `Form` / `List` + `Section`. iOS Settings is the pattern. Custom grouped cards only if the brand requires it — still keep one control per row.

## Filters

- Applied state is visible as **chips** with counts, not buried in a sheet the user already dismissed
- Chips are removable. “Clear all” exists
- Power users get “More filters”; everyone else sees 2–3 that matter
- Results update; do not require Apply unless the query is expensive — if you do, the button says “Show 128 stays”

## Logs, itineraries, dense lists

- **Group by day / meal / route**, not an infinite undated stack
- A **hero stat** for the session (miles, calories, total) so the list has a job
- Fixed row rhythm; metadata in a second line, `.secondary`
- Swipe actions for the frequent verb; don’t put four buttons on every row
- Sticky section headers

## What not to do

- One page with 20 unlabeled toggles
- Nested chevrons four levels deep without search
- Rebuilding Settings as a dashboard of equal tiles

## SwiftUI

- `@AppStorage` / a settings model, not scattered `UserDefaults` calls in views
- `.searchable` on a long settings list
- Child screens for anything that needs explanation or a preview

## Checklist

- [ ] Groups match the user’s language
- [ ] Each row has the right control
- [ ] Applied filters visible
- [ ] Dense lists have a hero and a beat
- [ ] Destructive actions isolated
