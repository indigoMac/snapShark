---
name: ios-ui-critique
description: Review an iOS screen or screenshot against senior UI heuristics and return ranked must/should/nice fixes. Use when the user asks to review UI, critique a screenshot, says a screen looks cheap, or wants App Store screenshot feedback.
---

# iOS UI critique

Read **ios-senior-ui-polish** (including its HIG cheat sheet) before commenting. Pull in the screen-type skill (home, detail, paywall, …) when the surface is obvious.

## Process

1. **One job** — Can you say what the screen is for? If not, that is the first finding.
2. **Levers** — Reach (thumb CTA), rhythm (scan line, grouping), native patterns (`TabView`, sheets, lists).
3. **Dials** — Did they quiet the surroundings, or only enlarge the hero?
4. **Refinement** — Priority, grouping, rhythm, visual weight. Blur test.
5. **States** — Empty, loading, error, success imagined? Missing states are findings.
6. **Copy** — Buttons outcome-shaped? Hard moments honest?
7. **HIG** — 44pt, Dynamic Type, glass on chrome only, Reduce Motion / Transparency.

Do not nitpick decoration before hierarchy.

## Output format

Lead with the screen’s job in one sentence, then:

- **Must** — Blocks shipping or makes the screen fail its job (no primary action, unreadable type, dark-pattern paywall, clipped Dynamic Type)
- **Should** — Senior vs junior (hero buried, equal-weight CTAs, centered body, promo over content)
- **Nice** — Craft (motion, illustration) only if Must/Should are clean

Each item: **location → problem → fix.** One line. No stacked adjectives.

If you have a screenshot, refer to regions (hero, list, bottom chrome), not pixel guesses you cannot see.

## Junior tells (quick scan)

- Everything the same size
- Centered paragraphs
- Generic icon grid instead of `TabView`
- Multiple filled buttons
- Placeholder hero (`--`, empty ring)
- Price far from CTA
- Gradient fills, rainbow plans, shadow on every card
- “Submit” / “OK” / “No data”

## SwiftUI notes in reviews

Name the API when the fix is structural: `.borderedProminent`, `.searchable`, `ContentUnavailableView`, `TabView`, `.monospacedDigit()`, `safeAreaBar` / toolbar, sheet vs push.

## Checklist for the reviewer

- [ ] Job sentence written
- [ ] Findings ranked Must / Should / Nice
- [ ] Each finding has a fix
- [ ] HIG and accessibility mentioned only where they fail
- [ ] No course jargon; plain product language
