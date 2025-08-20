# Modular Yoga Session App (POC)

This is a source-only Flutter project providing the **lib/** code, **assets/**, and **pubspec.yaml**.
To make it runnable (Android/iOS/Web), create a Flutter project shell and drop these files in.

## Quick Start

```bash
# 1) Create the shell project (empty)
flutter create modular_yoga_session_app
cd modular_yoga_session_app

# 2) Replace the project files with the provided ones:
#    - Overwrite pubspec.yaml with the one in this ZIP
#    - Replace /lib with the provided /lib
#    - Merge/copy /assets into the project root (create if missing)

# 3) Put your media files exactly here:
#    assets/images/Base.png
#    assets/images/Cat.png
#    assets/images/Cow.png
#    assets/audio/cat_cow_intro.mp3
#    assets/audio/cat_cow_loop.mp3
#    assets/audio/cat_cow_outro.mp3

# 4) Get packages and run
flutter pub get
flutter run   # or build APK
# Build release APK:
flutter build apk --release
```

> If you also want **web**, enable it inside the folder:
>
> ```bash
> flutter create .
> flutter run -d chrome
> ```

## Notes
- Uses `just_audio` for audio playback.
- JSON-driven, supports segments and loops.
- Play / Pause / Resume / Next controls, progress indicator, image/text syncing by timestamps.
