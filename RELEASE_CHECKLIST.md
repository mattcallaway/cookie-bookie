# Release Checklist 🚀

## Pre-Flight
- [ ] **Versioning**: Update `pubspec.yaml` version (e.g., `1.0.0+1`).
- [ ] **Icons**: Generate app icons using `flutter_launcher_icons`.
- [ ] **Splash**: meaningful splash screen (if native).

## Android Build
- [ ] **Signing**: Ensure `key.properties` is present (but NOT in git).
- [ ] **Build Command**: `flutter build appbundle`.
- [ ] **Permissions**: Check `AndroidManifest.xml` only requests INTERNET (and storage if needed for older Android).

## Firebase
- [ ] **Security Rules**: Deploy `firestore.rules` via `firebase deploy --only firestore`.
- [ ] **Indexes**: Watch logs for missing index warnings during smoke test.

## Manual Smoke Test
- [ ] **Clean Install**: Install on physical device.
- [ ] **Onboarding**: Create account, set avatar.
- [ ] **Core Loop**: Create recipe "Test Cookie". Add 2 ingredients. Save.
- [ ] **Persistence**: Kill app. Relaunch. Recipe exists.
- [ ] **Export**: Go to Me tab. Export data. Verify JSON file.
- [ ] **Sharing**: (If 2nd device available) Share recipe, verify visibility.

## Post-Release
- [ ] **Tags**: `git tag v1.0.0`.
- [ ] **Monitoring**: Check Firebase console for usage/crashes.
