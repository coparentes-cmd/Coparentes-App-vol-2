# Stage 8 screens

## App icon / splash
- `app-icon-after-1024.png` — iOS marketing source after Stage 8 (logo znak on `#F5EEE4`).
- Native splash: `LaunchScreen.storyboard` bg `#F5EEE4` + `LaunchImage` imageset.

## Notification icon (asset only)
- `ic_notification_white_192.png` — monochrome white silhouette for later Android wiring (Kinga: 2B).
- Also in `assets/branding/ic_notification_white{,_96,_192}.png`.

## integration_test/screenshots_test.dart
**NOT RUN** — full BEFORE (`rebrand/integration`) / AFTER simulator pass not executed in this Turn B session (Desktop/iCloud codesign risk + time). Visual regression covered by updated goldens after TD10 `--bg` → `#F5EEE4`.
