# Known issues, risks and roadmap

## Known issues and limitations

1. **Live Photo Lock Screen motion was never verified on a real device.** The files are valid (Photos accepts the pair). If users report "Motion not available", try a different length (1.5 to 2 s), 60 fps, HEVC, or the iPhone's native resolution in `Exporter.exportLivePhoto`.
2. **Speed snaps** to whole cycles per loop, so very low speeds all look the same (one cycle per loop). A longer loop gives finer control. This is by design, for seamless loops.
3. **The preview renders on the main thread** (CoreGraphics at 30 fps). It's fine today, but a heavier style might drop frames. Options: render on a background task, or port the soft layers to Metal or SwiftUI shaders while keeping export in CoreGraphics.
4. **The iPad portrait panel** is a fixed 250 pt height, which is cramped.
5. **The colour swatch** uses an invisible stretched `ColorPicker` over the tile. It works on iOS and Mac, but it's a hack.
6. **Deprecation warnings** with the 27 SDKs: `AVAssetWriterInput.isReadyForMoreMediaData`, the pixel-buffer and metadata adaptors, and `startWriting`. They still work. Migrate to the new `inputReceiver` APIs when the minimum OS allows.
7. **Command-line upload** via `xcodebuild -exportArchive` fails ("Failed to Use Accounts"). Use Organizer or the API key.
8. **Debug Mac builds aren't sandboxed** (needed for screenshot automation). Release is sandboxed, so always test file saving in a Release or Archive build before shipping.
9. **The StoreKit test config marks the IAP family-shareable**, but Family Sharing is off in App Store Connect. This affects local testing only.
10. **No unit or UI test targets.** `Tools/EngineHarness.swift` (contact sheet, seam check, test exports) and `-selfTest YES` serve as smoke tests.
11. **macOS has no native video wallpaper**, so Mac users need a third-party wallpaper app. The app says so after export.

## Risks

- **This repository is public.** It contains no secrets, and none should ever be added (API keys, `.p8` files, passwords, review contact phone numbers).
- **The App Store Connect API key in `~/.appstoreconnect` is shared by all Redhead Games apps.** Losing the Mac means making a new key.

## Pending release

- **New app icon** (19 Dec 2026, matching ThinkSync and MeetCost) is in the repo but not yet on the App Store. It ships with the next version (1.1, build 2).

## Roadmap ideas (none agreed)

These are suggestions for future sessions, not commitments. Discuss them with the owner before building.

- Verify Live Photo motion on device and tune the export if needed (highest priority).
- More styles in the same spirit (no animals or characters): plasma, waves, nebula, confetti, matrix/code rain, northern-lights variants.
- Save and load multiple designs (a gallery), and share designs.
- Preset templates and seasonal palettes.
- A Metal renderer for a smoother preview and faster 5K exports.
- iPad layout polish, and native Mac menus and shortcuts (⌘E to export).
- Localisation. Everything is currently English (U.K.) only.
- App Store optimisation: app previews (videos) for the product page, and an iPhone Duo screenshot set (App Store Connect announced these will be required from April 2027 for apps built with the iOS 27.1 SDK or later).
