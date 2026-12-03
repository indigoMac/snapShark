---
name: ios-onboarding
description: Design iOS first-session flows that activate users instead of dumping tours. Use when building onboarding, welcome, first-run, signup walls, permission priming, quizzes, or activation.
paths: "**/*.swift"
---

# iOS onboarding

Apply **ios-senior-ui-polish**. Never use the word “onboarding” in the UI.

## Pick an approach

1. **Value first** — Show the good stuff with no account (browse, play, peek). Best when content exists without identity.
2. **Taste before signup** — A short guided sample, then an account once they are invested. Default for most consumer apps.
3. **Signup wall** — Account first. Only when the product *is* private data, money, health records, or a team workspace.

Ask: Can they feel value without an account? If yes, do not wall. Delay **Sign in with Apple** until that moment.

## Activation

Activation is a **countable action**, not a login and not a screen.

Write: `A user is activated when they ____.`

Every screen before that either **pushes** (ask, permission, profile) or **pulls** (show value, sample data, success). If a step does neither, cut it.

When activation happens, acknowledge it (a real success screen — see **ios-empty-error-success**). Do not dump them into an empty home.

## Question screens — five ingredients

Longer flows convert when each step feels like a conversation. Do not optimize for “fewer screens” if that makes a dense form.

1. Progress that **fills** (not “Step 2 of 7” as the only cue). Do not start at 0% — endow a head start.
2. A real question plus a **why** subtitle in plain language. End the title with a question mark.
3. **Big tap cards** (icons + titles). Never dropdowns for 2–8 choices.
4. Obvious selected state (fill + outline).
5. One Continue. Label the outcome (“See my plan”), not “Next.”

Thumb-sized targets. One idea per step. Easy questions first.

## Permissions

Ask **after** the user has a reason. Title the system prompt with the benefit (`NSUserTrackingUsageDescription` and friends: what they get, not what you collect). In-app primer: one sentence why, then the system dialog. “Maybe later” — not a dark loop.

## SwiftUI

- `TabView` + `.tabViewStyle(.page)` or a custom step container with a filling `ProgressView`.
- Cards: `Button` with `.buttonStyle(.bordered)` / selected `.borderedProminent`.
- Sign in with Apple as a later step, not the hero of screen 1, unless approach 3 applies.
- Persist answers; back must not wipe the quiz.

## Checklist

- [ ] Approach matches whether value exists without an account
- [ ] Activation sentence is written and every step pushes or pulls toward it
- [ ] Question screens have all five ingredients
- [ ] Permissions and Sign in with Apple happen after value
- [ ] No “Welcome to onboarding” copy
