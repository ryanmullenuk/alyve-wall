# ALYVE WALL: development handover

This folder lets anyone (you, a new Claude account or another AI tool) pick up ALYVE WALL with nothing but this repository. GitHub is the single source of truth: nothing essential lives only in a chat, an AI memory or one Mac.

Last full audit: 15 December 2026.

## Status at a glance

| | |
|---|---|
| Live on the App Store | **Yes.** iOS 1.0 and macOS 1.0 are both *Ready for Sale* (checked via the App Store Connect API, 15 Dec 2026) |
| In-app purchase | `games.redhead.alyvewall.premium`, £1.99 non-consumable, **Approved** |
| Shipped code | Commit `107fa3a`, tagged `v1.0-build1`. No app code has changed since; later commits only add store assets and docs |
| Repository | `github.com/ryanmullenuk/alyve-wall`, **public**, single branch `main` |
| Website pages | `docs/` is served by GitHub Pages at https://redhead.games/alyve-wall/ (privacy, support, about) |

## Read in this order

1. [Product](01-product.md): concept, audience, every feature (done, partial, planned), design direction, monetisation, and the history of requests and feedback.
2. [Architecture](02-architecture.md): how the code is organised, key technical decisions and why, performance choices, and what was tried and failed.
3. [Build and release](03-build-and-release.md): building, signing, archiving, uploading, App Store Connect setup, regenerating screenshots and the icon, and debug launch arguments.
4. [Known issues and roadmap](04-issues-and-roadmap.md): bugs, limitations, risks and ideas for later.

## Ten-minute start for a new developer or AI

```bash
git clone https://github.com/ryanmullenuk/alyve-wall.git
cd alyve-wall
open AlyveWall.xcodeproj    # scheme AlyveWall, run on an iPhone simulator or "My Mac (Mac Catalyst)"
```

- No packages or dependencies: it's pure Apple frameworks (SwiftUI, CoreGraphics, AVFoundation, Photos, StoreKit 2).
- The scheme already uses `Products.storekit`, so the £1.99 purchase works in the simulator without App Store Connect.
- In Debug builds the crown screen has an **Unlock Premium for testing** switch.
- The rendering engine also builds on the Mac command line, which is the fastest way to check visual changes:

```bash
swiftc -O -parse-as-library AlyveWall/Engine/*.swift Tools/EngineHarness.swift -o /tmp/harness && /tmp/harness /tmp/alyve-out
```

## What is NOT in this repository (back these up separately)

These are secrets or machine-specific, so they must never go in a public repo:

- **Apple signing certificates and the developer account.** Team ID `82XX49T84C` (Ryan Mullen). Xcode's automatic signing recreates certificates and profiles on any Mac signed into that Apple Account.
- **The App Store Connect API key** in `~/.appstoreconnect/` (`aztlan.env` + `private_keys/AuthKey_*.p8`). It is shared by all Redhead Games apps. Keep a copy in a password manager. You can also make a new one in App Store Connect › Users and Access › Integrations.
- **Archives** in `build/` (ignored). Rebuild them from the tag.
- **The original background reference photo** (a dark gradient with an LED dot grid, teal top-left to orange bottom-right) that was sent in chat on 20 Oct 2026. It was lost from temporary storage. Its look is fully captured in code (`AlyveWall/Engine/Brand.swift`) and in the icon, so nothing depends on it.
- The ribbon "A" logo artwork **is** in the repo: `Tools/logo-a.png` and the `LogoA` image asset.
