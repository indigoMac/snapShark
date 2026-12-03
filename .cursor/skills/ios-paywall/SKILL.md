---
name: ios-paywall
description: Design iOS upgrade and StoreKit paywalls people can say yes to without cheap decoration or dark patterns. Use when building Pro screens, trials, subscriptions, plan pickers, or hard/soft/contextual paywalls.
paths: "**/*.swift"
---

# iOS paywall

Apply **ios-senior-ui-polish** and **ios-microcopy**. Sell the unlock, then the price.

## Five elements (all required)

1. **Clear reason** — One sentence for this moment, not “Go Premium.”
2. **Specific benefits** — Named capabilities with numbers. Icons + one line each. Adjectives without numbers are noise.
3. **Price shown clearly** — Plans visible. Annual and monthly if you offer both. What happens **after the trial**.
4. **Trust line with detail** — Charge date, amount, cancel window. “Cancel anytime” is a guarantee, not a footnote in 11pt grey.
5. **Respectful exit** — Labeled skip (“Maybe later”). Not only a tiny X.

## Type

| Type | When |
|---|---|
| **Hard** | The feature is gated; continue is impossible without pay or skip-out |
| **Soft** | Upgrade is optional; the free path still works |
| **Contextual** | Hits at the moment of need (export 4, extra project) — usually best |

Do not hard-wall the whole app on first launch unless the product cannot exist free.

## Plans

- Two options → people pick cheap. **Three** → middle is designed to win (keep cheapest + priciest as anchors).
- **Pre-select** the recommended plan. One highlight signal only (border *or* badge *or* filled button — not all three).
- Show savings on annual (“2 months free” often reads clearer than “Save 17%”).
- Unit-frame the cost (per week / per day) **and** show the real billed amount. Do not hide the real price.
- Round numbers feel premium; .99 feels promotional. Match the brand.
- Free vs paid comparison: ticks/crosses at a glance, not a spec sheet.

## Trial

Best pattern: card on file + **reminder before charge** + named cancel window.

Copy on the button names the reward (“Start 7 days free”), not “Subscribe.” Under the button: `7 days free, then $X/year. Cancel anytime.`

No surprises after the trial: the same amount and date they already saw.

## Layout (mobile)

```
hero of the unlock (screenshot, result, story)
benefit list (3–5)
plan picker (middle pre-selected)
primary CTA
trust line
skip
```

Thumb zone: price + CTA together. Do not put the only price on a distant headline and the button empty.

## Dark patterns (do not)

- Fake countdown scarcity
- Hidden skip
- Pre-checked “best value” that bills yearly without saying so
- Blocking cancel in-app when StoreKit subscriptions must be managed in Settings — be honest and deep-link to Manage Subscriptions

## SwiftUI / StoreKit

- `StoreKit` `Product` / `SubscriptionStoreView` as a baseline, then custom layout if you need the five elements
- Load products from the store; never hardcode a price that can drift
- Restore purchases control visible
- Test sandbox + Ask to Buy

## Checklist

- [ ] All five elements present
- [ ] Unlock pictured before price
- [ ] One recommended plan, one highlight
- [ ] After-trial amount and date in writing
- [ ] Labeled exit; Restore visible
