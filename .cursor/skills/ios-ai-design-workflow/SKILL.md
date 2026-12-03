---
name: ios-ai-design-workflow
description: Prompt and iterate on iOS UI with an agent — screenshot-first, constraints, two options when stuck, then SwiftUI. Use when generating screens, art-directing UI, or deciding which ios-* skill to apply.
---

# iOS AI design workflow

Skills beat one-off prompts. Load the **screen-type skill** plus **ios-senior-ui-polish**. Use this skill to run the loop.

## Brief before pixels

Feed, in order:

1. Job of the screen (one sentence)
2. Who it is for and the moment (first launch, returning, paywall after quota)
3. Constraints (iOS 26, SwiftUI, no custom tab bar, Reduce Motion)
4. Brand voice notes
5. A **screenshot** of a reference or the current screen — a screenshot beats a paragraph

Then: “Design this using ios-home-screen and ios-senior-ui-polish.”

## Constraints over extras

Say what **not** to do: no extra fonts, no gradient buttons, no fake tab bar, no centered body, no second filled CTA.

## Iterate in plain English

v1 is a draft. Direct like an art director: “Quieter meta. Hero is the balance. CTA in the thumb zone. TabView, not icons in the body.”

When something feels weak, **ask for two** directions, then pick and merge.

## Output

Prefer working SwiftUI in the app’s patterns over a disconnected HTML mock. If exploring layout only, say so. Map:

- Structure → `NavigationStack` / `TabView` / sheet
- Lists → `List` / `LazyVGrid`
- Primary → `.borderedProminent`
- Empty → `ContentUnavailableView` customized

## Critique loop

1. Implement
2. Run **ios-ui-critique** (Must / Should / Nice)
3. Fix Must, then Should
4. Stop before Nice if the job already reads

## Which skill

| Task | Skill |
|---|---|
| Any visual | ios-senior-ui-polish |
| First tab | ios-home-screen |
| First session | ios-onboarding |
| Blank/fail/done | ios-empty-error-success |
| Fields | ios-input-and-forms |
| Strings | ios-microcopy + ios-brand-voice |
| Upgrade | ios-paywall |
| Search | ios-search-and-discovery |
| Item page | ios-detail-screens |
| Cards / recap | ios-cards-and-results |
| Settings | ios-complexity-and-settings |
| Cancel / retain | ios-subscription-lifecycle |
| Motion | ios-motion |
| Type / dark | ios-typography-and-dark-mode |
| Store shots | ios-app-store-pages |
| Review | ios-ui-critique |

## Checklist

- [ ] Job sentence + screenshot or constraints in the prompt
- [ ] Named skills in the request
- [ ] Two options when stuck
- [ ] Critique before polish decoration
