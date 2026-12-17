---
name: mathhub
description: Develop, test, configure or release the MathHUB Form 2 probability app, including its Flutter UI, Emberlyn, Supabase backend, Royale and Android APK. Use within a MathHUB source checkout.
---

# MathHUB

Start from the repository root containing `lib/main.dart`, `packages/emberlyn_core` and `tool/package.json`. Read the relevant section of [the setup guide](../../../docs/SETUP.md) for machine setup, databases, server commands, tests and release targets.

## Choose the relevant checks

- Flutter pages use a shared shell and `part` files. Preserve BM and BI. Test narrow phones, large text, desktop, light/dark and both motion settings. Check new material icons against `test/icon_motion_test.dart`. Keep the web splash in sync with stored theme and motion preferences.
- Preserve question IDs, answer order and the `f2-c13-v1` mapping across the bundled bank, migrations, saved attempts and analytics. Compare migration timestamps against the target before applying any SQL. Use PGlite for learner-isolation and scoring tests.
- Emberlyn's SDK is in `packages/emberlyn_core`. Keep online consent, filtering, citations, the local fallback and the per-learner chat boundary. Use the mock Luna tests to avoid real API cost. Rebuild the local catalogue and function vocabulary together with `node tool/emberlyn_ai/bundle.mjs` after changing their sources.
- Edit `tool/model.js` and `tool/royale/` before regenerating web bundles. Keep all avatar names and indices aligned with the PNGs. Test QR expiry, camera teardown and WebRTC in a disposable room when changing networking. The loopback TURN service belongs to the preview.
- On Windows run `./tool/check-project.ps1` after installing dependencies. Add `-Browser` for the Chromium transport test. Use the guide for individual checks on other platforms.

## Release boundaries

- Review local and incoming changes from the implementation chats. Preserve unfinished work outside the selected release. Verify the destination repository, branch and current tip before an authorized push.
- The public repository `unDead41/MathHUB` uses `source` for application code, migrations, the function, assets and Android packaging. `main` contains compiled Pages output. Never merge the branches. Run `./tool/publish-pages.ps1` without switches to prepare a preview. Test the exact output under `/MathHUB/` with both renderers.
- Build the APK from the matching Pages directory. Inspect the version, signer and permissions. Keep the signing key, DPAPI files, secrets, local environments and student records outside Git. Upload only the signed APK as an Android release asset.
- Treat source pushes, public releases and production database changes as separate actions. Follow the user's scope. Report what was tested locally and on the published version, including any checks that still need a device or service.
