# inchby. — Every rep moves you forward

> **"No pressure, just progress."**

**Inchby** is a mobile-first social fitness app built with **Flutter (Android, iOS & mobile-framed Web)** designed around low-pressure beginner momentum, effort-normalized co-op trails, and 100% on-device AI.


## 📱 Download the App (APK)

**[Download Inchby APK from Google Drive](https://drive.google.com/file/d/16b2Y3cZSVHYHk1x6BnSWeLNMDd0TSQAb/view?usp=drivesdk)**

---

## Highlights & Non-Negotiable Principles

- **Zero Login / Instant Launch**: Opens directly into a working experience with a 20-second tap-only `QuickStartOverlay` (and 1-tap `Skip to Demo`).
- **True Mobile Frame Everywhere**: Full-bleed native UI on phones (`width <= 480`), centered matte-black `396 × 844` phone shell over `#020302` on laptops/tablets/web.
- **Exact Dark-Lime Editorial System**: `#050706` canvas, `#101A10` ambient radial glow, `#0E1410 → #151F16` cards, `#B7FF00` accent, Manrope typography with tabular figures, strictly **one solid lime primary button per screen**.
- **Effort-Normalized Stride Math**: Wall push-ups, knee push-ups, and full push-ups all earn `+4 m/rep`. A `160 m/day` anti-carrying squad cap prevents hard-carrying; overflow banks into the personal **Forever Ledger**.
- **Kind Recovery Loops**: **Campfire Shield** (`Not today` → `+20 m` Squad Warmth, zero streak-break guilt) and **Comeback Spark** (`3 min / 10 reps + 60 m bonus = 130 m`).
- **100% On-Device AI (Zero API Keys)**:
  - **ML Kit Pose Rep Counter** on Android & iOS with `#B7FF00` skeletal wireframe and bulletproof **Tap & Timer** fallback everywhere (including Web).
  - **3-Second Indian "Plate Check"** modeled on ICMR-NIN 2024 balanced food groups (English/Hinglish voice dictation, 1-tap Indian home-meal chips, local-only photo thumbnail — **zero calorie counting, zero medical claims**).
- **Zero Real PII**: All pre-seeded crew members (`Aarav`, `Meera`, `Kabir`, `Diya`) are 100% synthetic.

---

## Quick Architecture & Live-Edit Map

| Purpose | File |
|---|---|
| Theme tokens, gradients & typography | [`lib/theme/inchby_theme.dart`](lib/theme/inchby_theme.dart) |
| Vector brand mark, wordmark & 600 ms splash | [`lib/widgets/inchby_logo.dart`](lib/widgets/inchby_logo.dart) |
| Core components & laptop phone-frame shell | [`lib/widgets/inchby_components.dart`](lib/widgets/inchby_components.dart) |
| **Single source of truth** for Stride Math, caps & exercises | [`lib/data/stride_config.dart`](lib/data/stride_config.dart) |
| Riverpod state + `shared_preferences` persistence | [`lib/state/crew_notifier.dart`](lib/state/crew_notifier.dart) |
| URL-safe Base64 Baton codec (`?baton=` & `inchby://baton`) | [`lib/utils/baton_codec.dart`](lib/utils/baton_codec.dart) |
| Pure Dart kinematic pose rep engine | [`lib/services/pose_rep_engine.dart`](lib/services/pose_rep_engine.dart) |
| ICMR-NIN Indian food dictionary & Hinglish parser | [`lib/data/indian_foods.dart`](lib/data/indian_foods.dart), [`lib/services/plate_parser.dart`](lib/services/plate_parser.dart) |
| Screens (5 + Celebration Modal) | `lib/screens/` |
| Automated unit tests | [`test/stride_math_test.dart`](test/stride_math_test.dart) |

To live-edit any core rule during a walkthrough (e.g., `kDailySquadCap`, `kMetersPerRep`, `kWeeklyTrailGoal`, or exercise variants), open [`lib/data/stride_config.dart`](lib/data/stride_config.dart).

---

## Running & Building

```bash
flutter pub get
flutter run                        # Android / iOS / Chrome
flutter analyze                    # Static analysis
flutter test                       # Unit tests (Stride Math, Parser, Baton Codec, Pose Engine)
flutter build web --release        # Deployable mobile-framed web bundle
flutter build apk --release        # Android release APK
```

### Automated Cloud APK Build (GitHub Actions)
Push this repository to GitHub to automatically run [build-apk.yml](.github/workflows/build-apk.yml), which executes `flutter analyze`, `flutter test`, `flutter build apk --release`, and `flutter build web --release` on `ubuntu-latest` and uploads `inchby-release-apk` (`app-release.apk`) and `inchby-web-release` as downloadable artifacts. You can also trigger it manually from **Actions → Build Android APK & Web → Run workflow**.

### Testing Baton Handoff
- **Web**: Open `https://<your-host>/?baton=<token>` or use **Crew → Test Baton**.
- **Mobile**: Deep link `inchby://baton?data=<token>` or paste any link in **Crew → Test Baton**.

---

## Open-Source & Font Credits

- **Flutter** — BSD 3-Clause License (Google)
- **Google ML Kit Pose Detection** (`google_mlkit_pose_detection`) — Apache 2.0 / Google ML Kit Terms
- **Manrope** — SIL Open Font License (via `google_fonts`)
- **flutter_riverpod** — MIT License
- **shared_preferences** — BSD 3-Clause License
- **share_plus** — BSD 3-Clause License
- **camera** — BSD 3-Clause License
- **speech_to_text** — BSD 3-Clause License
- **image_picker** — Apache 2.0 / BSD 3-Clause License
- **flutter_launcher_icons** — MIT License
- **ICMR-NIN 2024 "My Plate for the Day"** — Public general-wellness reference (non-medical)

---

## Wellness Disclaimer

Inchby offers general wellness encouragement inspired by ICMR-NIN balanced plate principles. It does not count calories, diagnose injuries, prescribe diets, promise weight loss, or provide medical advice.
