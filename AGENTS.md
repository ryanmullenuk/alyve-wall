# Instructions for AI assistants

Start by reading `handover/README.md`, then the numbered files in `handover/`. They describe the product, architecture, release process and open issues. GitHub is the single source of truth for this project.

Ground rules:
- Keep the engine (`AlyveWall/Engine`) free of UIKit so it still builds on macOS with `Tools/EngineHarness.swift`. Run the harness after rendering changes and check the loop seam stays at about 0.
- Every motion must make a whole number of cycles per loop (`config.cycles(...)`), or exports will jump at the loop point.
- Pass `.environment(model)` / `.environment(store)` explicitly into every `.sheet`, or Mac Catalyst crashes.
- Test-only code stays behind `#if DEBUG` or `TESTER`. App Store builds are archived in Release without `TESTER`.
- No animals or characters as styles (an owner decision). Copy is in British English.
- This repository is public: never commit keys, `.p8` files, passwords or personal contact details.
- Don't bump the build number or upload to TestFlight or the App Store unless the owner asks.
- Update `handover/` when you change features, decisions or the release state.
