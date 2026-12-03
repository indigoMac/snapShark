---
name: ios-brand-voice
description: Keep one iOS product voice across buttons, empty states, errors, permissions, and loading. Use when writing or auditing strings, choosing tone, or when copy sounds like a different app on every screen.
paths: "**/*.{swift,strings,xcstrings}"
---

# iOS brand voice

One product, one speaker. **ios-microcopy** is the mechanics (verb + outcome). This skill is the **character** that must not collapse on empty, error, and loading screens.

## Defaults (override only if the brand book says otherwise)

- Address **you**, not “the user”
- Short sentences. Small words.
- Warm, not jokey, on money / health / kids / legal
- Personality is allowed on empty and wait states if the rest of the app already has it
- Never say “onboarding,” “error code,” or “null”
- First-person on commitment buttons when it fits (“I’m ready”) — not on destructive acts (“I’m deleting forever” is cute and wrong)

## Screen inventory (same voice)

| Surface | Job of the voice |
|---|---|
| Titles | Speak the user’s sentence |
| Buttons | Outcome they get |
| Empty | Calm + one invitation |
| Loading | Honest wait, or silence |
| Error | Adult, specific, on their side |
| Permissions | Benefit, then the ask |
| Paywall | Confident, not desperate |
| Cancel | Respectful, factual |

If empty is witty and the error is bureaucratic, pick one and fix the other.

## Constraints to put in a project skill later

When this repo is used inside an app, add a project-level voice file with: brand name, words to use, words to ban, reading level, and 3 example strings (good empty, good error, good CTA). Until then, use the defaults above.

## Checklist

- [ ] Empty / error / loading sound like the same product
- [ ] Banned: Submit, OK as a primary, No data, Something went wrong
- [ ] Sensitive surfaces stay straight
- [ ] Strings are localizable (no baked-in slang that cannot translate)
