# Product

## Concept and purpose

ALYVE WALL makes **animated wallpapers**. You pick an effect, up to five colours and optionally one image (a PNG logo or a photo). The app then exports the result as a seamlessly looping **MP4** for iPhone or Mac, a **Live Photo** for a moving iPhone Lock Screen, or a **still image**.

It was modelled on the "maker" at lullpane.com, deliberately **without the animals and characters**: gradients and ambient effects only.

The brief (20 Oct 2026, paraphrased):
- An iOS app for gradient wallpapers that can be saved as video for iPhone and Mac video wallpapers.
- Support for one PNG (such as a logo) or a photo.
- Saving as MP4 and as a high-quality Live Photo.
- Free exports carry a small corner watermark. A **£1.99 one-off** Premium purchase gives high-quality video from 1080p up to Mac sizes, plus iPhone sizes, with no watermark.
- Styles: Gradient, aurora, lava lamp, bokeh, starfield, rain, snow, dots, fireflies, clouds, petals, ripples.
- Name: **ALYVE WALL**, with an iOS icon.

## Audience

People who customise their phone and desktop: aesthetic and minimalist wallpaper fans, small businesses or creators who want a branded moving wallpaper with their logo, and Mac users who run a video-wallpaper app. The UK is the home market (en-GB, GBP pricing), and the app is on sale in all 175 regions.

## Features

### Implemented (shipped in 1.0)

**Styles (12):** Gradient, Aurora, Lava Lamp, Bokeh, Starfield, Rain, Snow, Dots, Fireflies, Clouds, Petals, Ripples. All of them are drawn live.

**Colours**
- 2 to 5 colours per design.
- 13 palettes: Alyve (the brand palette), Dusk, Ocean, Aurora, Candy, Ember, Forest, Peach, Midnight, Citrus, Mono, Sakura and Neon.
- "Surprise me" picks random harmonious colours.
- Tap a swatch to edit it; long-press to remove it.

**Image (one per design)**
- **Logo on top:** drag to move, pinch to resize, plus opacity and an optional "Gentle float" bob once per loop. Transparency is preserved.
- **Photo behind:** the photo fills the screen and the effect plays over it, with an adjustable "Effect colour wash".
- Images are downscaled to a 3000 px maximum and their orientation is fixed.

**Motion:** speed (0.25 to 3×), amount (density), size, glow (intensity), an optional "Dot screen" LED grid texture, loop length (5, 10, 15, 20 or 30 s) and "Shuffle layout" (new random seed).

**Preview**
- A live preview inside an iPhone or Mac frame, with an optional Lock Screen clock or Mac menu-bar overlay.
- Double-tap the preview to pause.

**Export**
- **MP4 video:**
  - iPhone sizes: 720×1280 (free), plus Premium 1080×1920, 1206×2622 and 1320×2868.
  - Mac sizes: 1280×720 (free), plus Premium Full HD, QHD, MacBook Air 13″, MacBook Pro 14″ and 16″, 4K and 5K.
  - Frame rate: 30 fps, or 60 fps with Premium.
- **Live Photo:** 3 s at 30 fps. 720×1280 with a watermark when free, 1080×1920 with Premium. It's saved straight to Photos, with instructions for setting it as a wallpaper.
- **Still:** a PNG.
- After exporting you can save to Photos, Save to Files ("Save to a folder…" on the Mac), or Share/AirDrop.

**Free vs Premium**
- **Free:** 720p, 30 fps and a small "ALYVE WALL" watermark. The watermark sits bottom-centre in portrait (clear of the Lock Screen torch and camera buttons) and bottom-right in landscape.
- **Premium (£1.99 once):** no watermark, all sizes, 60 fps and Full HD Live Photos. It's shared across iPhone, iPad and Mac, with Restore Purchase on the same screen.

**Other**
- Splash screen: the backdrop drifts into focus, then the ribbon "A" and wordmark resolve out of a blur and dissolve into the editor after about 2.5 s.
- Your design and image are saved automatically.
- iPad is supported. The layout is side-by-side on wide screens (Mac, iPad landscape) and stacked on iPhone.
- **Mac app** via Mac Catalyst, with the same bundle ID and purchase.

### Partially implemented

- **iPad:** works, but the portrait layout gives the control panel a fixed 250 pt height, so the panel is cramped while the preview is very large. It hasn't been tuned specifically.
- **Live Photo as wallpaper:** saving works (Photos accepts the pairing). Whether iOS shows motion on the Lock Screen ("Motion not available" is a known iOS quirk) **was never confirmed on a real device**.

### Discussed but not built

None of these were requested; they're only ideas (see the roadmap). The user explicitly said **no animals or characters**.

## Design direction

- **Dark, glowing, premium.** The brand backdrop has a near-black navy base (`#03051A`), with teal-green glowing at the left, plum lower left, ember red right and orange bottom right, all under a **fine LED dot grid**. This comes from the reference image the user supplied.
- **Icon:** the Redhead Games house style shared with **ThinkSync and MeetCost**: a charcoal gradient base, a soft lime glow, dim stacked bars, and a lime (`#D4F596`) card holding the app's symbol in dark ink. For ALYVE WALL the symbol is the ribbon "A" silhouette (changed 19 Dec 2026 at the owner's request; it was previously the white ribbon "A" on the dot-grid backdrop). The splash screen and in-app branding still use the white ribbon "A" and the dot-grid backdrop.
- **Accent gradient:** violet `#8B5CF6` → pink `#EC4899` → orange `#FA9F3D`. It's used for primary buttons, the selected tile border and the "ALYVE" half of the wordmark.
- **Premium colour:** gold gradient with a crown symbol.
- **Wordmark:** "ALYVE" (gradient) + "WALL" (white), SF Rounded heavy, widely letter-spaced.
- **Copy:** British English (colours, centre).

## UI and UX requirements

- Four tabs: **Style, Colours, Image, Motion**, plus a big **Export wallpaper** button.
- An iPhone/Mac toggle in the header changes the preview's shape and the default export target.
- Locked Premium options stay visible with a crown. Tapping one opens the Premium screen, and the free experience still works fully.
- Exports loop seamlessly with no visible jump.
- The test-unlock switch must **never** appear in an App Store build. It's compiled only for `DEBUG` or `TESTER`.

## Monetisation

- The app is free to download.
- One **non-consumable** in-app purchase, "ALYVE WALL Premium" (`games.redhead.alyvewall.premium`), costs **£1.99**. GBP is the base price, other regions are priced automatically, and it's on sale in all 175 regions. It's a one-off purchase, not a subscription.
- What Premium unlocks: no watermark, every size above 720p, 60 fps and the 1080p Live Photo.
- Family Sharing is **off** in App Store Connect. Turning it on can't be undone.
- There are no ads, analytics or accounts, and the privacy label says "Data Not Collected".

## History of requests and feedback

| Date | Request or feedback | Outcome |
|---|---|---|
| 20 Oct 2026 | Original brief (above) | App built: engine, 12 styles, export, StoreKit, first icon |
| 20 Oct | "how do i access" / "xcode is open nothing's happening" | Built and installed on the user's iPhone directly from the command line |
| 20 Oct | Wanted Remote Control | Turned on for the session |
| 20 Oct | Splash screen with motion and blur; use the supplied reference as the app background and put the supplied "A" on the icon; make a Mac app; create screenshots and a banner ready for review; "make a build without" (read as: without the test-unlock switch) | Done (see Architecture and Release). Watermark moved to bottom-centre so the Lock Screen camera button doesn't cover it |
| 21 Oct | "check i have done what i need" | Found that the IAP wasn't in the submission. Resubmitted iOS 1.0 together with the IAP, and macOS 1.0 separately |
| By 15 Dec | Both versions Ready for Sale, IAP approved | Live |
| 19 Dec | App icon should match ThinkSync and MeetCost | Icon redrawn in the shared style (lime card, ink ribbon "A"). Ships with the next App Store version |
