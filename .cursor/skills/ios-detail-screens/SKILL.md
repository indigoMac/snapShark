---
name: ios-detail-screens
description: Design iOS detail screens that make people act — want, then trust, then one CTA. Use when building item, product, place, profile, recipe, or listing detail views.
paths: "**/*.swift"
---

# iOS detail screens

Apply **ios-senior-ui-polish**. Three questions **in order**. Do not spec the object before they want it.

## 1. Do I want this?

Hero first: large photo, map, or the object itself. Crop big — do not shrink the whole thing into a postage stamp.

Title belongs to the hero (tight space under the image, more space above the next section).

## 2. Can I trust it?

Proof beats adjectives.

- Stars, counts, named reviews — numbers hold, “beloved” leaks
- Verified / sourced labels when they change the read
- Match proof to the fear (fit vs specs vs safety)

Keep proof scannable (one row), not a speech.

## 3. What do I do?

**One** obvious button. Label is the outcome (“Reserve”, “Add to bag”, “Start workout”) — category-dependent; “Buy now” is rarely the first verb.

**Price and CTA travel together** in the thumb zone (safe area above `TabView` or a pinned bar). Do not leave price in the header and the button empty at the bottom.

Secondary actions (share, save, connect) are icons or a menu — they must not leak equal weight.

## Below the fold

- Three strong benefits beat eight feature bullets. Demote extras; don’t delete if someone needs them later (disclosure group).
- Visual proof for claims you cannot feel from a sentence.
- Comparison facts in a quiet strip (time, difficulty, distance) — identical layout if this is one of many comparable cards.

## Layout skeleton

```
hero media
title + one-line verdict
proof row
deciding facts
primary CTA + price (pinned or immediately after facts)
details / benefits
```

## SwiftUI

- `NavigationStack` + `ScrollView` / `List`
- Pinned CTA: `safeAreaInset(edge: .bottom)` or toolbar — keep Liquid Glass on that bar, not on the photo
- `ShareLink`, context menus for secondary
- Images: `scaledToFill` in a bounded hero; load a high-res still, not a screenshot of a screenshot

## Checklist

- [ ] Hero answers “want” before specs
- [ ] Proof is specific
- [ ] One primary, in reach, with price
- [ ] Secondary actions quieter
- [ ] Benefits, not a spec dump, lead the rest
