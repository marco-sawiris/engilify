# Local v0.9 content pack

The complete v0.9 content pack is intentionally kept outside this public repository. A clean GitHub checkout is **not** a complete offline-content build.

## Required local inputs

Copy the private v0.9 files into the existing paths before building:

- `assets/bible.json`: exactly 66 canonical books, in the original order.
- `assets/deutero.json`: exactly 7 additional books, appended after the 66-book list. Never use an empty placeholder file.
- `assets/mark_commentary.json` and `assets/timings.json`.
- Cairo font files: `Cairo-400.ttf`, `Cairo-500.ttf`, `Cairo-600.ttf`, `Cairo-700.ttf`, `Cairo-800.ttf` under `assets/fonts/`.
- The three videos referenced by the original background manifest under `assets/vid/`.
- All image files referenced by `assets/bg/manifest.json`.
- All ambient audio files referenced by `assets/ambient/manifest.json`.
- Reader recordings under `assets/audio/` using the original v0.9 filenames.

The manifests are restored from the v0.9 source commit. Do not replace them with reduced manifests merely because local media files are absent.

## Validation

From the project root, run:

```sh
dart run tool/verify_local_inputs.dart
flutter pub get
flutter analyze
flutter test
flutter build apk
```

The verifier checks the 66 + 7 book split, required JSON/font files, and every media path referenced by the restored manifests. A successful source-code check does not replace an APK build or Android 10 device test.

## Privacy and licensing

The private content pack is not committed to this repository. Do not upload Bible text, commentary, timings, reader recordings, images, videos, or fonts to the public repository without a separate rights and redistribution review. A source-code license does not grant rights to third-party content. ORSO files remain unclassified until their format is identified; no decryption or import is implied.
