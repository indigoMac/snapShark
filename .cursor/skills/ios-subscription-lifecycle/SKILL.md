---
name: ios-subscription-lifecycle
description: Design post-subscribe iOS UX — visible value, settings retention, and cancel flows with honest friction. Use when building subscription management, streaks, trials ending, churn, pause, or cancel.
paths: "**/*.swift"
---

# iOS subscription lifecycle

**ios-paywall** gets the yes. This skill is everything after. Apply **ios-microcopy**. No dark patterns.

## After the charge (first 30 seconds)

The investment is invisible until you show it.

- Confirm what they unlocked (not a generic “Welcome to Premium”)
- Put them **in** the paid feature, not back on the paywall
- Teach one thing they paid for

## Make staying visible

Retention is designed, not a banner.

- Streaks, rings, libraries, exports — **things they built**
- Progress that would hurt to lose must be **real** (see **ios-ux-psychology** loss aversion)
- Settings is a retention surface: plan, renewal date, what they have. Do not hide the subscription row

Layer time: today (streak), week (goal), year (recap). Do not only nag.

## Manage and billing

- Show plan, price, next bill, and a link to **Manage Subscriptions** (StoreKit / App Store). You cannot fully cancel an auto-renewable IAP only inside a custom flow — be honest
- Restore purchases
- Change plan: downgrade as a first-class path

## Cancel flow (good friction)

Order:

1. **Alternatives** — pause, skip a cycle, switch plan, turn off a noisy feature
2. **Downgrade** if a cheaper plan exists
3. **Why** — specific reasons (chips), not a blank textarea first. Ask why **late**, not as a wall before they can leave
4. **Value reminder vs discount** — reminder when they have unused value; discount when price is the objection. Do not always coupon
5. **Confirm** with equal-weight buttons. State what happens to data (“Read-only, nothing deleted until DATE”)

Labeled, tappable cancel. No hidden gestures, no infinite extra screens, no fake “are you really really sure” loops.

Win-back after they leave is allowed if it is honest and rare (email/push they opted into) — not a blocking sheet every launch.

## Dark patterns (do not)

- Confirm shaming (“No, I hate saving money”)
- Unreadable legal as the only cancel path
- Disappearing the skip control
- Claiming they must call support to cancel a StoreKit sub

## SwiftUI

- `SubscriptionStoreView` / `Transaction.currentEntitlements` for status
- Deep link: `itms-apps://apps.apple.com/account/subscriptions`
- Settings row: renewal date from StoreKit

## Checklist

- [ ] Post-purchase lands in the unlocked value
- [ ] Subscription status obvious in Settings
- [ ] Cancel offers alternatives, then an honest exit
- [ ] Data fate is stated
- [ ] StoreKit manage/restore present
