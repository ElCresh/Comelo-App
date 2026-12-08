# Comelo App

Mobile app for Comelo, an open source, self-hosted pantry and food expiry manager.

Built with Flutter. Android is the published target; iOS is built but not distributed.

- Android application ID / iOS bundle ID: `com.andreacrescentini.comelo`

## Requirements

- Flutter (stable channel)
- Android SDK, and a JDK compatible with the project's Gradle version (JDK 17 to 24 for Gradle 8.14)
- Xcode, for iOS builds only

## Run

```bash
flutter pub get
flutter run
```

By default the app talks to the hosted server (`https://api.comeloapp.com`).

To use a local server, pass its address at build time. On the Android emulator the
host machine is reachable at `10.0.2.2`:

```bash
flutter run --dart-define=COMELO_SERVER=http://10.0.2.2:8000
```

Plain `http` is only allowed in debug builds.

## Checks

```bash
flutter analyze
flutter test
```

## Release build

Release builds are signed with an upload key that lives outside the repository. Create a
keystore somewhere safe, then add `android/key.properties` (git-ignored) with four fields:

```properties
storeFile=/path/to/upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Then build the app bundle:

```bash
flutter build appbundle --release
```

The bundle is written to `build/app/outputs/bundle/release/app-release.aab`.

Without `android/key.properties`, `flutter build appbundle --release` fails. A release APK
(`flutter build apk --release`) still builds, signed with the debug key, and cannot be published.

## License

Copyright the Comelo contributors. Licensed under the [GNU Affero General Public License v3.0 only](LICENSE).
Contributions are accepted under the [Comelo CLA](CLA.md); see [CONTRIBUTING.md](CONTRIBUTING.md).
