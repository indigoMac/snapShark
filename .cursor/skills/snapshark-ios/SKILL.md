---
name: snapshark-ios
description: >-
  Build and ship the SnapShark iOS app with native SwiftUI, on-device photo
  processing, a dive logbook, StoreKit Pro, TestFlight, and App Store
  submission. Use when the user mentions the iOS app, SwiftUI, Xcode,
  Simulator, TestFlight, App Store, or shipping SnapShark on iPhone.
---

# SnapShark iOS

## Product

Ship a native SwiftUI app. Do not wrap the Next.js site in a web view.

Keep photo and video processing on device: format conversion, background removal, underwater color correction, and print packages. The dive logbook covers trips, sites, dives, and the map.

Pro is a subscription. On iOS, sell digital Pro with StoreKit. Do not send iOS users through the existing Stripe checkout for digital features. Read `app-store-review` rule `rules/3-business.md` before adding purchase, restore, or account-linking code.

## Skills

Load `apple-hig` before layout or navigation decisions, then the matching `ios-*` skill. Apply `ios-senior-ui-polish` on every visual change. Use `ios-paywall` and `ios-subscription-lifecycle` for Pro. Run `app-store-review` before TestFlight or submission. Use `ios-app-store-pages` for screenshots and the store listing.

## Tools

- With the project open in Xcode, use `xcode-tools` to build, test, read issues, render a SwiftUI preview, and search Apple documentation.
- Use MobileBuildMCP to scaffold, build, boot a simulator or device, and snapshot the UI. Check dark mode before calling a screen done. Workflows live in `.mobilebuildmcp/config.yaml`.
- Use `ASC-Core`, `ASC-Distribution`, `ASC-TestFlight`, and `ASC-Monetization` for the listing, screenshots, TestFlight, review submission, and the Pro subscription. Credentials stay in the macOS Keychain via `npx -y @erayendes/asc-mcp@3.3.0 setup`. Never put a `.p8` key in the repo or in `mcp.json`.
- Add a profile only when the work needs it: `general` for categories, age rating, and availability; `marketing:customer-reviews` after launch; `provisioning` for certificates and devices.

## Done

A screen is done when it builds, the simulator shows empty, loading, and error states, and Dynamic Type and dark mode still read clearly. A release is done when `app-store-review` has been applied to the diff and TestFlight has a build.

## This Mac

Full Xcode 26.3 or later is required. Command Line Tools alone cannot build or run `xcrun mcpbridge`. After installing Xcode, point the active developer directory at it:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

Then enable Xcode > Settings > Intelligence > Xcode Tools.
