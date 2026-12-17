# Emberlyn Core for MathHUB

This directory contains the local dependency used by MathHUB's bilingual Chapter 13 tips. It comes from the private `unDead41/emberlyn-ai` repository at tag `v0.3.1`, commit `9b9340bf82c46a2efb76c52671ec869f7816d4e9`. Only the package's `lib/` and `pubspec.yaml` plus the upstream Dart analysis configuration were copied. Keep this directory in local build snapshots. The pinned package uses `crypto 3.0.7`.

The host adapter in [emberlyn_tips.dart](../../lib/emberlyn_tips.dart) maps known pages to Chapter 13 facts. The floating companion in [emberlyn.dart](../../lib/emberlyn.dart) requests a numbered tip in the current language. The session is in memory and closes after each lookup. The adapter has no text input, persistent history, remote responder, voice service or avatar assets.

For a later SDK update, replace the pinned files together from the same trusted revision, or point the app dependency at `packages/emberlyn_core` using a published private Git commit. Update the revision here and review `pubspec.lock`. Run these checks from the MathHUB root.

```powershell
flutter pub get
dart analyze lib test packages
flutter test --no-pub --concurrency=2
flutter build web --wasm --no-web-resources-cdn --base-href '/MathHUB/'
```
