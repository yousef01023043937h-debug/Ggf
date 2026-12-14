# Building the Android APK

This repository contains the complete, buildable Godot 4 project. The APK
itself is produced by the Godot editor with the Android export templates
(no external asset downloads; everything is code).

## One-time setup

1. Install **Godot 4.3+** (standard build).
2. In Godot: *Editor → Manage Export Templates → Download and Install*.
3. Install **Android Studio** (for the SDK) or just the command-line tools;
   note the SDK path.
4. In Godot: *Editor → Editor Settings → Export → Android*, set the
   Android SDK path and enable the debug/release keystore auto-generation.

## Export

1. Open `project.godot` in Godot.
2. *Project → Export → Android* (the preset in `export_presets.cfg` is
   already configured: package `com.yousef01023043937h.arrowpuzzle`,
   portrait, icon, no unnecessary permissions).
3. Click **Export Project**, save as `builds/ArrowPuzzle.apk`
   (`builds/` is git-ignored).
4. Install on a device: `adb install builds/ArrowPuzzle.apk`.

## Release checklist

- [ ] Version code/name bumped in the export preset.
- [ ] Release keystore configured (do not ship the debug keystore).
- [ ] Run the headless test suite one final time.
- [ ] Test on a real mid-range device at 60 FPS and a low-end device.

## Notes

- No internet permission is requested; the game is fully offline.
- First launch generates all audio procedurally (fast, <1s on modern
  devices) — this is intentional and keeps the APK tiny.
