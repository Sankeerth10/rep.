# rep. — Afterhours iOS starter

Native SwiftUI starter for the offline-first fitness app. Includes adaptive Afterhours theme, Today, Gym Mode, an exercise library, and local SwiftData set logging. **Not yet compiled or tested in Xcode**; validate on your Mac.

## Generate and run on a Mac

1. Install Xcode from Apple and open it once.
2. Install XcodeGen (`brew install xcodegen`). It is a free project generator, not an app runtime dependency.
3. From this repository folder, run:

```bash
xcodegen generate
open Rep.xcodeproj
```

4. In Xcode, select the **Rep** target → Signing & Capabilities → select your personal development team and change the sample bundle identifier (`com.example.rep`) if required.
5. Pick an iPhone simulator and run (`Cmd+R`). Minimum target: iOS 17.

## Design tokens

- Dark canvas `#17191E`; dark surface `#292C33`
- Light canvas `#F6F6F1`; light surface `#FFFFFF`
- Hero accent `#D9FF79` (dark); accessible toned accent `#7A9A3C` (light)
- Foreground ink `#202228`; adaptive native type styles
- Rounded cards 22 pt; primary buttons 15 pt

## Important boundaries

- The seven-day strip and Full Body A are **illustrative**, not a completed scheduling engine.
- The starter includes 6 seed exercises, not 40.
- To show an animation, add a licensed MP4 to the `Rep` source folder with the exact filename referenced by `Exercise.mediaName`; XcodeGen will copy resources from this source tree. The app deliberately shows a placeholder when media is absent.
- The guidance is generic and does **not** claim to document a particular GoodLife machine model.
- Sets use **kg** in this starter. The planned kg/lb preference and richer exercise completion are not implemented yet.
- Tapping Start creates a new in-memory session ID; completed sets persist locally. Session resume, backups, adjustable scheduling, substitutions, nutrition and data migration remain future work.
- No GitHub repository or local laptop folder has been accessed or modified automatically.

## Privacy / infrastructure

No external network calls, cloud account, analytics SDK, AI API, or recurring infrastructure cost. SwiftData persists logs on-device; removing the app may remove the stored data. Add export before relying on it as a permanent training diary.

## V2 update (October 2026)

- Today: interactive Monday–Sunday selector; set each weekday as Gym, Home or Rest; select a workout template. Saved locally with UserDefaults.
- Exercises: searchable library grouped by major muscles with Gym/Home equipment filters and detail screens.
- Workout launch: uses the selected template for Gym Mode; completed sets remain in SwiftData.
- Exercise detail: setup, movement, muscles, offline video placeholder.

**Media:** No third-party MP4s are bundled because redistribution licences have not been verified. If licensed assets are acquired, place matching `*.mp4` files in `Rep/Media` (for example `chest_press.mp4`), regenerate the project, and verify playback. Existing `ExerciseLoopPlayer` intentionally shows a placeholder otherwise.

**Limitations:** This V2 patch is based on the original starter ZIP, not a live checkout of your GitHub repo. It has not been built using macOS Xcode in this environment. Day assignments are recurring weekly templates rather than historical date-specific schedules; workout session UUIDs currently reset when tapping Start. Full 40-exercise coverage, workout resumption, proper migration and production-level session history are subsequent milestones.

**Install to existing repo:** From your cloned repository root (where `project.yml` is located), copy the ZIP contents over matching files, then run `xcodegen generate` and build with Xcode. Review changes with `git diff` before committing.
