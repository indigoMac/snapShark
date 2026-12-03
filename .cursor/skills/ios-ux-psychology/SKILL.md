---
name: ios-ux-psychology
description: Apply ethical UX psychology on iOS — framing, defaults, goal-gradient, loss aversion, peak-end, and reciprocity. Use when designing motivation, streaks, defaults, paywalls, onboarding progress, or cancel copy. Never for deception.
paths: "**/*.swift"
---

# iOS UX psychology

Use these to **help people finish jobs they already want**. If a pattern only works when the truth is hidden, do not use it.

## Framing

The same fact, different label. Lead with the true half that helps (“75% lean” vs “25% fat”). Do not invert a fee into a fake discount.

## Descriptive norms

“Most people in this situation do X” **when true**. Weak percents backfire (“8% donate” tells 92% to skip). Prefer counts of actions if adoption is low.

## Curiosity gap

Show a real score plus the worst finding; lock the rest only if paying is the product. Teasers need **one true number**. Do not fake “14 issues” you did not compute.

## Certainty

Lock a number, name a date, state a guarantee. Ranges feel risky. “Cancel anytime” plus a date beats “maybe later.”

## Goal gradient

People work harder near the finish. **Do not start progress at 0%.** Endow a head start that reflects work already done (account created, first answer). Perceived remaining distance matters more than raw counts.

## Loss aversion (four tests)

A loss prompt is allowed only if it is:

1. **Real** — it actually happens
2. **Theirs** — they built or earned it
3. **Specific** — counts and names
4. **Verifiable** — still true after refresh

Streaks and libraries qualify. Fake scarcity and “other shoppers” theater do not.

## Defaults

Smart: matches intent, uses context, easy to undo.  
Dark: pre-checked marketing, hidden opt-out, pretending a paid plan is the standard.

## Show, don’t ask

Surface recents, predicted values, and known context before a keyboard. Recognition over recall.

## Peak-end

Memory is the **high point** and the **last screen** — unexpected help, not fireworks. Design success and cancel endings on purpose (**ios-empty-error-success**).

## Reciprocity

Give value before the ask. A gift with strings is not a gift (forced email gate before any use, unless the product cannot work without it).

## Aesthetic-usability

Polish tier 1 (alignment, type, spacing, one accent) before illustration and motion. Pretty does not fix a broken job — but ugly makes a fair job feel harder.

## Checklist

- [ ] Pattern would still be honest if the user read a footnote
- [ ] Progress endowed; defaults serve them
- [ ] Loss copy passes the four tests
- [ ] Peak and ending designed
- [ ] No fake social proof or fake scarcity
