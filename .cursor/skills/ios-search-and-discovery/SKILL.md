---
name: ios-search-and-discovery
description: Design iOS search, browse, and filter screens that do not feel like raw lists. Use when building search, discovery, explore, category grids, or filter sheets.
paths: "**/*.swift"
---

# iOS search and discovery

Apply **ios-senior-ui-polish**. A search screen that is only a `List` of strings feels like a database dump.

## Before they type

The empty search is a discovery surface:

- Recent queries
- Suggested destinations / people / files with enough info to tap without typing
- Shortcuts (“Near me”, “This week”)
- Personal routine at the top when you know one (weekday coffee, Monday standup)

Use `.searchable` + `searchSuggestions`. Do not start with a blinking cursor and a blank table.

## Results

- **Group** by type (People / Projects / Files) when mixed
- **Photo + title + one fact** beats a 4-line text row
- Sort with intent (relevance, distance, recency) — expose the sort, don’t hide a bad default
- Atmosphere: category grids can have personality (tint, photography) without becoming a marketing site
- Personal: “For you” only if it is real; fake personalization is worse than a clean list

## Filters

Effortless:

- Icon + label chips; **applied filters visible** with counts
- Result count updates live
- Sheet or `.inspector` — not a second full app
- Easy clear. Do not trap people in zero results (see **ios-empty-error-success**)

Avoid 12-filter forms. Start with 2–3 that change the set; park power filters behind “More.”

## No results

Typo fix, widen filters, create action. Never a dead end.

## SwiftUI

```swift
.searchable(text: $query, prompt: "Places, food, hotels")
.searchSuggestions { /* recents + priced suggestions */ }
```

- Tokens for applied filters (`filter` chips in a horizontal `ScrollView`)
- `List` with sections; or a `LazyVGrid` of cards for visual catalogs
- Keyboard: search submit, dismiss on scroll

## Checklist

- [ ] Empty search already offers recents/suggestions
- [ ] Results grouped or carded, not a raw dump
- [ ] Filters show what’s on and how many hits
- [ ] Zero results have an exit
- [ ] Search field is the system pattern, not a custom website bar
