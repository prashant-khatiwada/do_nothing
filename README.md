# Do Nothing — Be Here Now 🧘

A minimalist Flutter mindfulness app for stillness, guided breathing, and ambient sound meditation.

Collect **Zen Points** for staying present — purely a personal, non-monetary progress score saved locally on your device.

## ✨ Modes

The app is built around 3 focused tabs:

1. **Stillness** *(silent)*
   - Choose a style before every session:
     - **Hands Off**: set your phone down after a 3-second settle countdown. Moving, touching, or noise (if enabled) ends the session.
     - **Finger Hold**: rest one finger gently on the circle. Lifting, sliding, or moving the device ends the session.
   - Optional microphone sound detection (off by default, configurable in Settings).
   - Optional session goals: `Open`, `1m`, `5m`, or `10m`.
   - Collects **+0.1 Zen Points/sec**.

2. **Breath** *(silent)*
   - Large animated breathing circle with an expanding halo ring and a live `4 → 1` countdown.
   - Clear cues (`Breathe in slowly…` / `Breathe out slowly…`).
   - Collects **+0.5** on inhale and **+1.0** on exhale.
   - Motion and touch end the session.

3. **Meditation** *(ambient soundscapes)*
   - Close your eyes and listen with no motion, touch, or mic interruption.
   - Includes **9 open-license ambient sound loops** (~4 MB total, compressed `.m4a`).
   - Live volume slider and clean **Finish Session** button.
   - Collects **+0.1 Zen Points/sec**.

## 🌿 Zen Points

- Saved locally on your device via `SharedPreferences`.
- Tracks current balance, lifetime total, best session duration, and total sessions.
- Batched persistence every 5 seconds, on session end, and on back exit.
- **No monetary value, no ads, no accounts, no cloud sync.**

## ⚙️ Settings & About

- **Stillness & Breath**: Motion sensitivity (`0.1–1.0`), optional mic sound detection toggle, and sound sensitivity (`-60` to `-20 dB`).
- **Meditation**: Default ambient volume slider.
- **General**: Haptic feedback toggle and **one opt-in Daily Reminder** notification (no permission prompt on launch).
- **About**: Credits & Licenses sheet listing all ambient sounds, creators, licenses, plugins, and Flutter's open-source license viewer.

## 🔊 Ambient Sound Credits

All tracks in `assets/sounds/` are open-license (`CC0 / Public Domain` or `CC BY`), compressed to ~60-second AAC (`.m4a`) loops:

| Sound | Creator & Source | License |
| :--- | :--- | :--- |
| 🌊 Ocean Waves | [Dsw4 — Waves.ogg (Wikimedia Commons)](https://commons.wikimedia.org/wiki/File:Waves.ogg) | Public Domain |
| 🌧️ Rain | [barkenov — Soft rain.WAV (Freesound #640655)](https://freesound.org/people/barkenov/sounds/640655/) *(via Lightweight-Weather-and-Skies)* | CC0 1.0 |
| 🌲 Forest Night | [Goldenboy76 — Quiet Night Atmosphere (Freesound #857163)](https://freesound.org/people/Goldenboy76/sounds/857163/) *(via Lightweight-Weather-and-Skies)* | CC0 1.0 |
| 🔥 Fireplace | [inchadney (Freesound #132534)](https://freesound.org/people/inchadney/sounds/132534/) *(via Muges/ambientsounds)* | CC0 |
| 🍃 Gentle Wind | [felix.blume (Freesound #139337)](https://freesound.org/people/felix.blume/sounds/139337/) *(via Muges/ambientsounds)* | CC0 |
| 💧 Stream | [mystiscool (Freesound #7138)](https://freesound.org/people/mystiscool/sounds/7138/) *(via Muges/ambientsounds)* | CC BY |
| ⛈️ Thunderstorm | [RHumphries (Freesound #2523)](https://freesound.org/people/RHumphries/sounds/2523/) *(via Muges/ambientsounds)* | CC BY |
| 🐦 Birds | [Thimras — park_ambience_birds.wav (OpenGameArt)](https://opengameart.org/content/park-ambiences) *(via Lightweight-Weather-and-Skies)* | CC0 1.0 |
| 🔔 Singing Bowl | [JAMBATI eu — Nepalese Full Moon singing bowl (Wikimedia Commons)](https://commons.wikimedia.org/wiki/File:Sound_recording_of_a_hand-forged_Nepalese_Full_Moon_singing_bowl_(346.3_Hz,_F4).wav) | CC BY 4.0 |

## 🏗️ Project Structure

```text
lib/
├── main.dart                         # App entry & Provider setup
├── theme/
│   └── app_theme.dart                # Dark purple & yellow flat theme
├── models/
│   └── game_mode.dart                # GameMode & StillnessStyle enums
├── screens/
│   ├── home_screen.dart              # 3-tab hub & Meditation sound picker
│   ├── session_screen.dart           # Unified Stillness / Breath / Meditation screen
│   ├── game_over_screen.dart         # End-of-session summary
│   └── settings_screen.dart          # Minimal settings & About / Credits sheet
├── services/
│   ├── background_sound_service.dart # 7 ambient sound loops & playback
│   ├── motion_detector.dart          # 3D calibrated accelerometer + gyroscope
│   ├── sound_detector.dart           # Optional mic dB level monitor (cleans temp files)
│   ├── zen_coins_service.dart        # Local Zen Points & session stats storage
│   ├── settings_service.dart         # Persisted user preferences
│   ├── notifications_service.dart    # Opt-in daily reminder notification
│   └── permissions_service.dart      # Microphone permission helper
├── widgets/
│   ├── flat_button.dart
│   └── flat_card.dart
└── utils/
    ├── logger.dart
    └── result.dart
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (`>=3.10.0`)
- Xcode (iOS 15.0+) or Android Studio
- Physical device recommended for motion and microphone detection

### Setup & Run

```bash
flutter pub get

# iOS only
cd ios && pod install && cd ..

flutter run
```

### Tests & Analysis

```bash
flutter analyze
flutter test
```

## 🙏 Credits

Inspired by [rork-do-nothing--earn-everything](https://github.com/rpoks/rork-do-nothing--earn-everything).

**Idea by nepa**
