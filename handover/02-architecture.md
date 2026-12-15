# Architecture

## Stack

- SwiftUI app targeting iOS 17+ (iPhone and iPad) and Mac Catalyst ("Optimize for Mac", device family 6).
- Swift 6 language mode. No third-party dependencies.
- Xcode project format 77 with **file-system-synchronized folders**: any file in `AlyveWall/` is automatically part of the target, so there's no need to edit `project.pbxproj` when adding files.
- One target, `AlyveWall`, with bundle ID `games.redhead.alyvewall` and team `82XX49T84C`.

## Code map

```
AlyveWall/
  App/
    AlyveWallApp.swift   App entry, splash then editor, Mac window limits, DEBUG demo and self-test hooks
    EditorModel.swift    @Observable state: config, device target, overlay image; autosave
    PhotoSaver.swift     Saves video, image and Live Photo to Photos (add-only permission)
  Engine/                Pure CoreGraphics/AVFoundation, no UIKit, so it compiles on macOS too
    WallpaperConfig.swift  RGB colour, styles, overlay settings, config (tolerant Codable), palettes, seeded RNG
    WallpaperRenderer.swift  Draws one frame of any style at any size (used by preview AND export)
    Brand.swift            The brand backdrop (glows plus LED dot grid), used by icon, store art and UI
    Exporter.swift         Export sizes, AVAssetWriter MP4/MOV writer, Live Photo pairing, still PNG
  Store/PremiumStore.swift StoreKit 2 non-consumable; tester switch only when DEBUG or TESTER
  UI/
    EditorView.swift     Adaptive layout plus Style, Colours, Image and Motion panels; style thumbnails
    LivePreview.swift    TimelineView preview with renderer cache, logo drag/pinch, device chrome
    ExportSheet.swift    Export options, progress, result actions; ExportJob runs off the main thread
    PremiumView.swift    Paywall
    BrandBackdrop.swift  SwiftUI backdrop and the animated SplashView
    Theme.swift          Colours, wordmark, slider row, badge
  Assets.xcassets        AppIcon (1024 px single size), LogoA (ribbon "A"), AccentColor
  AlyveWall.entitlements        Release Mac sandbox: user-selected files, network client, photos
  AlyveWall-Debug.entitlements  Debug Mac: NOT sandboxed, so screenshot automation can write files
  PrivacyInfo.xcprivacy  UserDefaults (CA92.1) and file timestamp (C617.1) reasons; no tracking
Products.storekit        Local StoreKit config (scheme uses it)
Tools/                   Mac command-line tools: engine harness, icon maker, App Store artwork composer, ExportOptions.plist
AppStore/                Store copy, raw captures, final screenshots, header banner, IAP review shot
docs/                    Public website (GitHub Pages): index, privacy, support
```

## Key decisions and why

1. **One CoreGraphics renderer for both preview and export.** What you see is exactly what gets exported. Each frame is a pure function of `phase` (0 to 1 through the loop) plus the config.
2. **Seamless loops by whole-number cycles.** Every motion is `sin(2π·k·phase)` or `fract(start + k·phase)` where `k` is an integer, so frame 0 follows the last frame exactly. `WallpaperConfig.cycles(base)` turns the speed slider into whole cycles per loop. This means speed **snaps**, and very slow speeds all round up to one cycle. The harness checks the seam: the difference between phase 0 and phase ≈1 should be about 0.
3. **Soft layers are drawn small and scaled up.** Colour fields, aurora, lava and clouds are drawn into an offscreen bitmap of at most about 560 px and scaled up with high-quality interpolation. That's fast, and the blur comes free. Crisp particles, the logo and the watermark are drawn at full resolution.
4. **Lava Lamp uses per-pixel metaballs** on that small buffer, with smoothstep edges, plus wax pools at the top and bottom.
5. **Deterministic randomness.** `SplitMix64` is seeded from `config.seed` and a per-style salt, so a design re-renders identically and Shuffle changes only the seed.
6. **Video encoding:**
   - H.264 High up to 4096 px wide, HEVC above that (5K). Bitrate is about 0.2 bits per pixel per frame for H.264 and 0.12 for HEVC, with a keyframe every second.
   - BT.709 colour tags.
   - Frames are rendered straight into pooled `CVPixelBuffer`s.
7. **Live Photo recipe:**
   - A JPEG with Apple maker-note key `17` set to a content identifier.
   - A MOV whose top-level metadata carries the same `com.apple.quicktime.content.identifier`, plus a timed-metadata track `com.apple.quicktime.still-image-time` at the mid-point frame.
   - The pair is saved with `PHAssetCreationRequest` using `.photo` and `.pairedVideo`.
8. **Mac via Catalyst, same bundle ID** (`DERIVE_MACCATALYST_PRODUCT_BUNDLE_IDENTIFIER = NO`), so App Store "universal purchase" shares the £1.99 IAP.
9. **Saved designs survive app updates.** `WallpaperConfig.init(from:)` uses `decodeIfPresent` with defaults, so adding a field never wipes a user's design.
10. **Sheets get explicit `.environment(...)`.** On Mac Catalyst, sheets did not inherit `@Environment` objects and **crashed**. Every `.sheet` now passes `model` and `store` explicitly. Keep doing this for any new sheet.
11. **Mac sheets are sized** with `.frame(minWidth: 560, minHeight: 760)` under `#if targetEnvironment(macCatalyst)`. The default Mac sheet was too small for the size list.
12. **The editor is built behind the splash**, only after the title lands (`onReveal`). Building it at launch, especially rendering the 12 style thumbnails, made the splash stutter.

## Performance notes

- Engine timings at 270×585 on an Apple Silicon Mac: 1 to 14 ms per frame depending on style. A 5-second 4K MP4 renders in about 2.4 s. A 1080p Live Photo takes about 0.4 s.
- The preview renders at no more than 2× the screen scale and 30 fps, on the main thread. That's fine on modern devices, but it's the first thing to move off the main thread (or to Metal) if a heavier style is added.
- Style thumbnails are cached by style plus palette hex codes, and the cache is cleared above 120 entries.

## Tried, and what happened

| Attempt | Result |
|---|---|
| Upload builds with `xcodebuild -exportArchive` (destination upload) | **Fails** with "Failed to Use Accounts" (Xcode account auth). Builds were uploaded through **Xcode Organizer › Distribute App**. Other Redhead apps now upload with the ASC API key (`xcrun altool`); see Build and release. |
| Capture Mac screenshots with `screencapture` | Blocked because the shell has no Screen Recording permission. Replaced by an in-app debug snapshot (`-demoSnapshot`). |
| Snapshot a window with a sheet open on Mac | Mac sheets are separate system windows that `drawHierarchy` can't see. Now the sheet is captured alone and the artwork tool lays it over a main-window shot. |
| Reading the sandboxed app's container from the shell | Blocked by macOS privacy. Fixed by building Debug for Mac unsandboxed and writing to an absolute path. |
| `form_input` on App Store Connect's React `<select>`s | Ignored. Values had to be set with the native setter plus `input`/`change` events. |
| iPhone 6.9″ (1320×2868) screenshots | App Store Connect's "medium display" slot wanted 6.3″ (1206×2622), so both sets were made. |
| Header banner as JPEG | Rejected ("invalid extension"). The header slot takes PNG only. |
| Simulator control tool | Crashed repeatedly. `xcrun simctl` launch/screenshot plus launch arguments were used instead. |
