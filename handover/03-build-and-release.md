# Build and release

## Identifiers

| Thing | Value |
|---|---|
| Bundle ID (iOS, iPad and Mac) | `games.redhead.alyvewall` |
| Team | `82XX49T84C` (Ryan Mullen) |
| App Store Connect app | **ALYVE WALL**, Apple ID `6825091083`, SKU `alyvewall001`, primary language English (U.K.) |
| In-app purchase | `games.redhead.alyvewall.premium`, non-consumable, Apple ID `6825092861`, £1.99 base (GBP) |
| Categories | Graphics & Design, then Photo & Video |
| Age rating | 4+ |
| Privacy | Data Not Collected. Policy: https://redhead.games/alyve-wall/privacy.html |
| Support / marketing | https://redhead.games/alyve-wall/support.html, https://redhead.games/alyve-wall/ |
| Released | 1.0 (build 1) on iOS and macOS, both Ready for Sale |

## Toolchain

- Xcode 27.x. On this Mac `xcode-select` points at the Command Line Tools, so prefix commands with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`, or run `sudo xcode-select -s /Applications/Xcode.app`.
- Signing is automatic. Pass `-allowProvisioningUpdates` on the command line.

## Everyday builds

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -project AlyveWall.xcodeproj -scheme AlyveWall -destination 'generic/platform=iOS Simulator' build
xcodebuild -project AlyveWall.xcodeproj -scheme AlyveWall -destination 'platform=macOS,variant=Mac Catalyst' -allowProvisioningUpdates build
```

To install on a plugged-in iPhone:

```bash
xcrun devicectl list devices
xcodebuild -project AlyveWall.xcodeproj -scheme AlyveWall -destination 'id=<UDID>' -derivedDataPath build/dd -allowProvisioningUpdates build
xcrun devicectl device install app --device <UDID> build/dd/Build/Products/Debug-iphoneos/AlyveWall.app
```

## Releasing a new version

1. Bump `MARKETING_VERSION` (for example 1.1) and `CURRENT_PROJECT_VERSION` (2, 3 and so on) in the target's Debug and Release settings. Builds must have unique numbers.
2. Archive both platforms in **Release**. Release has no `DEBUG` and no `TESTER` flag, so the test-unlock switch and all demo hooks are compiled out:

```bash
xcodebuild -project AlyveWall.xcodeproj -scheme AlyveWall -configuration Release -destination 'generic/platform=iOS' -archivePath build/AlyveWall-iOS.xcarchive -allowProvisioningUpdates archive
xcodebuild -project AlyveWall.xcodeproj -scheme AlyveWall -configuration Release -destination 'generic/platform=macOS,variant=Mac Catalyst' -archivePath build/AlyveWall-Mac.xcarchive -allowProvisioningUpdates archive
```

3. Upload. Use either of these:
   - `open build/AlyveWall-iOS.xcarchive`, then in Organizer click **Distribute App › App Store Connect**. Repeat for the Mac archive.
   - Or use the team API key (see the handover README for where it lives). `Tools/ExportOptions.plist` is the export config. `xcodebuild -exportArchive ... -exportOptionsPlist Tools/ExportOptions.plist` failed here with "Failed to Use Accounts". The API-key route (`xcrun altool --upload-app` with `--apiKey/--apiIssuer`) is what other Redhead apps use.
4. In App Store Connect, create the new version for each platform, choose the build and update "What's New".
5. Submit iOS and Mac. **Any new in-app purchase must go in the same submission as a version.** In this App Store Connect version you add it from the IAP's own page (**Add for Review**), and it joins the draft submission. Check the submission says "2 Items" before submitting.

### TestFlight builds with the test switch

Archive with `SWIFT_ACTIVE_COMPILATION_CONDITIONS=TESTER` to include "Unlock Premium for testing". Never submit that build for App Store review.

## App Store artwork pipeline

All of this is in `AppStore/`:
- Copy: `description.txt`, `promo.txt`, `keywords.txt` (iOS), `subtitle.txt`, `notes.txt` (review notes) and `iap.txt`. The Mac listing uses a variant description and keywords (`live wallpaper,animated,gradient,desktop,video wallpaper,aurora,lava lamp,background,4k,5k`) that were typed into App Store Connect directly.
- `raw/` holds the captures. `screenshots/{iphone-6.9,iphone-6.3,ipad-13,mac}/` holds the captioned results. There's also `header-3840x1646.png` (product page header, PNG only) and `iap-review.png`.

**Recapturing iPhone and iPad shots** (simulators: iPhone 17 Pro Max, iPad Pro 13-inch):

```bash
xcrun simctl status_bar <dev> override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcrun simctl launch --terminate-running-process <dev> games.redhead.alyvewall -noSplash YES -forcePremium -demoStyle aurora -demoPalette Aurora -demoTab style -demoTarget iphone -demoLogo NO -demoGrid NO
xcrun simctl io <dev> screenshot AppStore/raw/phone-1.png
```

The six scenes and their arguments:

| Shot | Arguments |
|---|---|
| 1 | aurora / Aurora / style |
| 2 | lavaLamp / Neon / colours |
| 3 | bokeh / Alyve / image, `-demoLogo YES` |
| 4 | starfield / Midnight / motion / `-demoGrid YES -demoSheet export` |
| 5 | clouds / Dusk / style / `-demoTarget mac` |
| 6 | gradient / Alyve / `-demoSheet premium -hideTester YES`, without `-forcePremium` |

**Recapturing Mac shots.** Debug Catalyst build, window snapshot at 1440×900 pt (2880×1800 px):

```bash
open -n build/dd/Build/Products/Debug-maccatalyst/AlyveWall.app --args -noSplash YES -hideTester YES -demoWindow 1440x900 -demoSnapshotDelay 6 -demoSnapshot "$PWD/AppStore/raw/mac-1.png" -forcePremium -demoStyle aurora -demoPalette Aurora -demoTab style -demoTarget mac
```

For shots with a sheet, capture `mac-Nbase.png` (no sheet) and `mac-Nsheet.png` (with `-demoSheet ...`) separately.

**Composing the final artwork:**

```bash
swiftc -O -parse-as-library AlyveWall/Engine/*.swift Tools/AppStoreShots.swift -o /tmp/shots && /tmp/shots AppStore
for f in AppStore/screenshots/iphone-6.9/*.png; do sips -z 2622 1206 "$f" --out AppStore/screenshots/iphone-6.3/$(basename "$f"); done
```

**Icon:**

```bash
swiftc -O -parse-as-library AlyveWall/Engine/*.swift Tools/MakeIcon.swift -o /tmp/makeicon
/tmp/makeicon Tools/logo-a.png AlyveWall/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
```

## Debug-only launch arguments

They're read through `UserDefaults`, so each must be followed by a value (for example `-noSplash YES`).

| Argument | Effect |
|---|---|
| `-noSplash YES` | Skip the splash |
| `-forcePremium` | Unlock Premium (a bare flag) |
| `-hideTester YES` | Hide the test switch on the Premium screen |
| `-demoStyle <style>` / `-demoPalette <name>` / `-demoTab <tab>` / `-demoTarget iphone\|mac` | Set the scene |
| `-demoLogo YES\|NO` | Use or remove the ribbon "A" as the logo |
| `-demoGrid YES\|NO` / `-demoDensity 0.6` | Texture and density |
| `-demoSheet export\|premium` | Open a sheet after 1 s |
| `-demoWindow 1440x900` | Fix the Mac window size |
| `-demoSnapshot <path>` / `-demoSnapshotDelay <s>` | Write a PNG of the window (Mac: just the sheet if one is open) |
| `-selfTest YES` | Export an MP4 and a Live Photo and save both to Photos (prints `SELFTEST ...`) |

## Website (privacy and support)

- The `docs/` folder is published by GitHub Pages from `main /docs`.
- The owner's GitHub Pages uses the custom domain `redhead.games`, so the pages appear at `https://redhead.games/alyve-wall/`.
- Edit the HTML and push; the site updates in about a minute. Keep the privacy policy accurate if data practices change. It currently says nothing is collected.
