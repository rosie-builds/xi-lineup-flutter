# التشكيلة XI — XI Lineup

Football team builder for Android, built with Flutter.

## What it does
- Green painted pitch (mowing stripes, grass texture, chalk lines, goal nets).
- Players as draggable shirts with photo, number and name; tap an empty slot to pick a player.
- Bench strip with drag and drop both ways.
- 9 formations; switching keeps the same eleven (players stay in their own position group).
- Squad screen: add, edit, delete players; name, number, position, photo from gallery or camera.
- 8 kit presets.
- Multiple teams saved locally as JSON in the app documents folder.
- Arabic-first RTL with an English toggle.
- Matchday poster export (1080x1350 PNG) through the Android share sheet.

## Screenshots

| Lineup screen | Matchday poster export |
| --- | --- |
| ![lineup](docs/screenshots/lineup-filled.png) | ![poster](docs/screenshots/poster-export.png) |

**Status:** the arm64 release APK builds (signed with the debug key), but the app has
not been run on a physical device yet, so treat it as untested on hardware.

## Build
    flutter pub get
    flutter build apk --release --target-platform android-arm64   # phone APK
    flutter build apk --release                                   # universal APK

Requires Flutter 3.50+ and JDK 17. The release build is signed with the debug key
(sideload only, not Play-ready).

## Tests
    flutter test test/formations_test.dart test/app_flow_test.dart
    flutter test test/screenshots_test.dart   # writes ./screenshots

## Layout
    lib/models.dart        Player, Team, Kit, lineup moves
    lib/formations.dart    9 formations + remap on shape change
    lib/store.dart         JSON persistence (file, plus in-memory for web)
    lib/widgets/pitch_painter.dart   grass + chalk lines
    lib/widgets/jersey.dart          shirt painter
    lib/widgets/player_token.dart    player on the pitch, bench chip
    lib/widgets/poster.dart          matchday poster
    lib/screens/           teams, lineup, squad, player editor, poster

## Fonts
El Messiri (Arabic UI) and Anton (numbers), both SIL Open Font License,
licence texts in assets/fonts/.

Demo photos in test/demo_data.dart are AI-generated faces used only by the
screenshot tests; they are not bundled in the APK.
