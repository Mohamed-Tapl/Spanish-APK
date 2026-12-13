# Solara — Offline-First Spanish Mastery for Android

**Solara** is a 100% offline-first Flutter Android application designed for deep, clutter-free Spanish acquisition from **CEFR A1 through B2**, combining SM-2 spaced repetition, strict daily unlock testing, gender color coding, Tap-to-Peek Arabic translations, situational phrasebooks with cultural notes, interactive mini-dialogues, intensive boss exams, and rapid verb conjugation drills.

## Architecture
- **Framework:** Flutter (Material 3, Null-Safe Dart) + `flutter_riverpod`
- **Structure:** Feature-First Clean Architecture (`lib/core/`, `lib/data/`, `lib/features/`)
- **Offline Storage:** Pre-seeded SQLite (`sqflite`) indexed across 3,000 Spanish words (`A1`: 500, `A2`: 600, `B1`: 900, `B2`: 1,000), 200 situational phrases, 20 multi-turn mini-dialogues, and 16 CEFR milestones.
- **Audio:** Offline Android TTS (`flutter_tts`) supporting `es-ES` and `es-MX` at **1.0x** and **0.75x** speeds.
- **Backup & Restore:** Local JSON export/import of Personal Dictionary, SRS state, streaks, and 16-week activity history.

---

## Push to GitHub & Download the APK

1. Create a new GitHub repository (e.g., `solara-spanish`).
2. Commit and push the project to the `main` branch:
   ```bash
   git add .
   git commit -m "Build Solara offline Spanish mastery app"
   git branch -M main
   git remote add origin https://github.com/<your-username>/<your-repo>.git
   git push -u origin main
   ```
3. Open your repository on GitHub and click the **Actions** tab.
4. Select the **Build Solara Android APK** workflow run (triggered automatically on push, or click **Run workflow** manually).
5. Once the run completes, scroll down to **Artifacts** and download **`Solara-Spanish-APK`** (contains `app-release.apk`, ready to sideload on Android).

## Local Dataset Validation
```bash
dart run tool/validate_datasets.dart
```
