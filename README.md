<p align="center">
  <img src="Rep/Assets.xcassets/AppIcon.appiconset/Icon-1024.png" width="128" alt="rep. app icon">
</p>

<h1 align="center">rep.</h1>

<p align="center">
  <b>Pick your time. Press start. Lift.</b><br>
  A video-guided workout app for iPhone that works entirely offline.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17%2B-202228" alt="iOS 17 or later">
  <img src="https://img.shields.io/badge/SwiftUI-7A9A3C" alt="SwiftUI">
  <img src="https://img.shields.io/badge/SwiftData-7A9A3C" alt="SwiftData">
  <img src="https://img.shields.io/badge/dependencies-0-202228" alt="No third-party dependencies">
</p>

<p align="center">
  <img src="docs/screenshots/demo.gif" width="30%" alt="Demo: changing the workout length, starting the session and moving from warm-up to strength">
  <img src="docs/screenshots/exercise.png" width="30%" alt="Chest Press guide with video and setup steps">
  <img src="docs/screenshots/plan.png" width="30%" alt="Weekly plan with home and rest days">
</p>

Tell rep. how long you have, from 30 to 90 minutes, and it builds a complete session: warm-up, strength work and cool-down. Every movement comes with a video, and every set is saved as you log it. There is no account to create, and your training data stays on your phone.

## What it does

**Fits the time you have.** Choose from 7 gym and home workouts. Each one adapts to 30, 45, 60, 75 or 90 minutes by changing the number of exercises and sets.

**Shows you how.** All 39 exercises include a looping video, setup steps, movement cues and the muscles worked. Videos play silently, so your music keeps going.

**Tells you what to aim for.** Your last result is filled in for you, with a target for the next one: one more rep, or 5 lb more once you reach the top of the rep range.

**Adapts mid-workout.** Machine taken? Swap in an alternative that suits where you're training. Rest timers are built in.

**Picks up where you left off.** Close the app partway through and resume at the same exercise, with your sets intact.

**Plans your week.** Start from a preset with one to four gym days, then set any day to Gym, Home or Rest.

## Under the hood

rep. is written in Swift using only Apple frameworks.

| Part | How it works |
| --- | --- |
| **Plan builder** | Turns a workout, a duration and the available equipment into an ordered session. It is separate from the UI, so it can be tested directly. |
| **Sessions** | Each workout stores its own copy of the plan in SwiftData. Swapping an exercise changes that session and leaves the original workout untouched. |
| **Set logging** | Every edit is written to SwiftData immediately, which is what makes resuming reliable. |
| **Weekly plan** | Stored as a small Codable value in UserDefaults. |
| **Video** | Clips ship inside the app and loop with AVFoundation, so there is nothing to stream or download. |
| **Design** | One shared theme and set of components, with light, dark and system appearance. |

The unit tests build every workout at every duration (35 combinations) and check that each has a warm-up, strength work and a cool-down. They also check that every exercise has its video, and that exercises needing a door anchor stay out of home workouts until you turn them on.

```text
Rep/
├── Models/   Exercises, workouts, plan builder, sessions and logged sets
├── Views/    Today, Workout, Exercises and Plan
├── Design/   Colours and shared components
└── Media/    Video player and exercise clips
RepTests/     Unit tests
```

## Run it

You need a Mac with Xcode.

```bash
git clone https://github.com/Sankeerth10/rep.
cd rep.
open Rep.xcodeproj
```

Choose an iPhone simulator running iOS 17 or later and press `Cmd+R`. To install it on your own iPhone, select your team and a unique bundle identifier under **Signing & Capabilities**.

The project file is generated from `project.yml`. If you add or move files, run `xcodegen generate` ([XcodeGen](https://github.com/yonaskolb/XcodeGen)).

## Credits

Exercise videos are from [Free Exercise DB with Videos](https://github.com/buzops9/exercisedb), used under the [MIT License](Rep/Media/LICENSE-free-exercise-db-with-videos.txt).

---

<p align="center">Designed and built by <a href="https://github.com/Sankeerth10">Sai Sankeeth Koduri</a>.</p>
