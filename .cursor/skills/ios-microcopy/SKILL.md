---
name: ios-microcopy
description: Write iOS UI copy that converts — buttons, headlines, errors, permissions, paywalls, and hard moments. Use when rewriting strings, Localizable.strings, button labels, alerts, Info.plist usage descriptions, or empty-state text.
paths: "**/*.{swift,strings,xcstrings}"
---

# iOS microcopy

Half the screen is words. Write like a person. Apply **ios-brand-voice** when a consistent tone is needed.

## Buttons

**Verb + what I get.** The button is the outcome, not the mechanism.

| Don’t | Do |
|---|---|
| Submit / OK / Continue | Start my free week / Delete project / See my plan |
| Sign up | Create account — takes a minute |
| Allow notifications | Keep me posted |
| Skip | Maybe later |
| Get started | Start my first day |

`OK` and `Cancel` must be answerable from the buttons **alone**. Prefer “Delete project” / “Keep editing.”

One line **under** a purchase button: price + what happens next. Do not plant fear (“You can cancel”) in a way that sounds like a warning unless it is a legal trust line — then be specific (date, amount).

## Titles

Speak **to** the user. Question marks on questions. No database headers (“Account details” → “Tell us about yourself” + why).

Never say “onboarding.” Name the job they came to do.

Specific beats clever. Features become outcomes: run “so what?” until you have a payoff, then put the payoff first.

## Hard moments

### Errors
Name the cause. Prove work is safe. Button names the fix (“Retry save”).

### Failed payment
“Your bank declined this card” beats “Payment failed.” Stake: what they still have. CTA: “Update payment.”

### Permissions
Benefit in the title. Limits in a sentence. `Info.plist` usage strings match. Concrete verb.

### Paywall
Name the **moment** (“You’ve used all 3 free exports”). Picture the unlock. Exit: “Maybe later,” equal visual weight to a skip — not a hidden X only. Full paywall structure is **ios-paywall**.

### Cancel
Respect the decision. Facts, not scare copy. Buttons equal weight (“Cancel plan” / “Keep Plus”). Alternatives belong in **ios-subscription-lifecycle**.

### Sensitive fields
Why before the field. Reassure in the sentence (“Encrypted, asked once”), not a buried policy link.

## Voice collapses here

Empty, loading, and error are where products sound like another company. Write them on purpose. Loading: “Putting your space together…” if the wait is real; otherwise no chatter.

## SwiftUI

- `LocalizedStringKey` / String Catalog. Buttons take `LocalizedStringResource`.
- System alerts: title = situation, message = detail, actions = outcomes.
- Do not ship `Text(error.localizedDescription)` as the only copy.

## Checklist

- [ ] Primary button is verb + outcome
- [ ] Alert actions make sense with the title hidden
- [ ] Permission string states a benefit
- [ ] Hard-moment copy names the moment, not the component
- [ ] No “Submit,” “OK,” or “No items to display”
