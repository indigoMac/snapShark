---
name: ios-empty-error-success
description: Design iOS empty, no-results, error, loading, and success states so each one hands the user a next move. Use when building blank screens, zero results, alerts, failures, first-run empties, or confirmation screens.
paths: "**/*.swift"
---

# iOS empty, error, loading, success

Every non-content state must be **active**: it names the situation and offers one next move. Apply **ios-senior-ui-polish** and **ios-microcopy**.

## Empty — four patterns

Pick one. Do not show a grey void and “No data.”

| Pattern | When | Move |
|---|---|---|
| **Teach** | The product has a gesture or command to learn | Inline hint in the canvas (slash menu, swipe row) — not a modal tour |
| **Preload** | An empty workspace looks broken | Sample items the user can poke (clearly marked as examples if needed) |
| **Invite** | Starting from nothing is honest | Calm illustration or SF Symbol + one CTA + why it matters |
| **Delight** | Personality is the product | Empty can joke; money/health/payroll stays warm words, no mascot |

Copy: “Nothing here yet” beats “No items to display.” Always one start action (“Create your first project — takes a minute”).

## No results

Not a wall.

- Offer a typo correction if you have one
- Chip to widen or clear filters (show count)
- Shortcut to create the missing thing
- Popular or recent searches if the field is empty — that belongs in **ios-search-and-discovery**

## Error

Three beats, in order:

1. **What broke** — specific (“Couldn’t save your last edit”), not “Something went wrong”
2. **Work is safe** — if it is (“Draft kept · 2:14 PM”)
3. **Named fix** — button is the action (“Retry save”), not “OK”

Protect in-flight work. Prefer inline or a sheet over a modal that deletes context. `alert` buttons must be readable alone.

## Loading

- Skeleton or placeholder that matches the layout’s rhythm, not a blocking spinner covering a finished screen
- Copy can narrate (“Putting your space together…”) if the wait is long; otherwise stay quiet
- Honor Reduce Motion: no looping glass blobs

## Success

This is a **peak-end** moment. The middle of the flow is forgotten; this screen is remembered.

- Show **what they made** (receipt, map, score, new document) — not only a checkmark
- One obvious next step
- Skip fake confetti if Reduce Motion is on; a clear layout beats particles

## SwiftUI

- Empty: `ContentUnavailableView` is a start — replace generic titles with job-specific copy and a button
- Errors: throw to a view that still shows the document; `error.localizedDescription` is not UI copy
- Success: navigation to a results view, not a toast that vanishes before they read it (toast is extra, not the only confirmation)

## Checklist

- [ ] Empty has a pattern and a CTA
- [ ] Zero results offer a way out
- [ ] Error names cause, safety, and fix
- [ ] Success shows the artifact + next step
- [ ] Loading doesn’t steal the layout
