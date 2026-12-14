<p align="center"><img src="assets/icon.svg" width="72" alt=""></p>

# My Health

A health monitor app designed for elderly users — big text, big buttons, simple words. Built with Flutter for Android and iOS.

## Features

- **My Medicines** — check off doses by time of day (Morning / Noon / Evening / Night). Checkmarks reset automatically each day. Daily reminder notifications (8 AM / 1 PM / 6 PM / 9 PM).
- **My Numbers** — log blood pressure, blood sugar and heart rate with large +/− steppers, no typing needed. Recent readings are listed in plain language.
- **Send to family** — share the last readings via the phone's share sheet (WhatsApp, SMS, …).
- **Get Help** — one giant button that calls a saved helper's number, with a confirmation step.
- **Languages** — English, සිංහල, தமிழ் — switchable in-app from the home screen.

## Design principles

- Minimum text size ~17px, large touch targets (56px+), high contrast
- Flat navigation with a large back button — no hidden menus
- Plain, friendly language; positive feedback ("All medicines taken — well done!")
- Red is reserved exclusively for emergency actions
- All data stays on the device (no account needed)

## Building

```bash
flutter pub get
flutter run -d chrome        # preview in browser
flutter build apk --release  # Android APK
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`

## Project structure

```
lib/
  main.dart           # app entry, theme, home screen
  store.dart          # data models + local persistence
  notifications.dart  # daily medicine reminders
  meds.dart           # medicine list & scheduling
  vitals.dart         # BP / sugar / heart-rate recorder
  emergency.dart      # SOS & helper contact
  ui.dart             # shared design system
  l10n.dart           # translations (EN / SI / TA)
```

## Testing

```bash
flutter test
```
