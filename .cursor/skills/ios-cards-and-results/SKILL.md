---
name: ios-cards-and-results
description: Design iOS cards, confirmation screens, and results/summaries with one focal object and a clear next step. Use when building card lists, payment success, quiz results, monthly recap, receipts, or empty-result states.
paths: "**/*.swift"
---

# iOS cards and results

Apply **ios-senior-ui-polish**.

## Cards

A card is a **tap target with a hierarchy**, not a bordered rectangle.

- **Photo fills** the top (or the leading edge on horizontal cards). Do not letterbox a tiny icon in a huge pad.
- **Name + price** (or name + the deciding fact) are the loudest type
- **One** primary tap. Extra buttons on a card fight the list’s scroll
- Meta stays quiet (time, category, distance) — one row
- Progress, maps, or ticket-stub shapes when that *is* the object (delivery, boarding, course)

Identical card geometry when the user is **comparing** (flights, products). Anchor price in the same corner.

Junior: equal padding, hairline border, 5 grey labels, two same-size buttons.  
Senior: image, two type levels, one action or a whole-card tap.

## Results and confirmation

Lead with **the moment and the money** (or the score, the time, the thing they made). A giant checkmark with no artifact is a wasted peak.

| Screen | Lead with |
|---|---|
| Payment | Amount + what they bought (receipt, not a tick) |
| Quiz / test | Score as a readable object (ring, number + comparison) |
| Search results | Best match as a card, not a wall (see **ios-search-and-discovery**) |
| Monthly summary | Trend + one insight, then the list |
| Empty results | A door: fix query, clear filters, create — not “0 results” |

Show what they made. Then one next step. Peak-end: this is often the last thing they see.

## SwiftUI

- `LazyVGrid` / `List` with `label` style buttons wrapping the card
- Whole-card `NavigationLink` or `Button`; don’t nest competing `Button`s
- `.monospacedDigit()` for money and scores
- Success: dedicated view in the stack, not only a toast

## Checklist

- [ ] Card: image, loud name/price, one tap
- [ ] Comparable cards share geometry
- [ ] Results show the artifact, not only a check
- [ ] Empty results open a path
- [ ] One next step
