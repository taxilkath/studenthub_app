# Student Hub app

The Android and iOS app for [Student Hub](https://github.com/sandeshlim1992/studenthub), the helpdesk for LSST, UKBC
and FSB students and staff. One Flutter app: students, agents and admins each get their own tabs after sign-in.

The plan and the phases: [`docs/PLAN.md`](docs/PLAN.md). Rules for working in this repo: [`CLAUDE.md`](CLAUDE.md).

## Set up (Windows, no admin rights needed)

| Tool | Where |
|---|---|
| Flutter (stable) | `C:\Users\<you>\dev\flutter`, its `bin` on the user `Path` |
| JDK 21 (Microsoft build, zip) | `C:\Users\<you>\dev\jdk21`, `JAVA_HOME` |
| Android SDK command-line tools | `C:\Users\<you>\dev\android-sdk`, `ANDROID_HOME` |

```sh
flutter config --android-sdk %ANDROID_HOME% --jdk-dir %JAVA_HOME%
flutter doctor --android-licenses
flutter pub get
```

iOS builds need a Mac or a cloud build (Codemagic).

## Run

```sh
flutter run                     # production, https://ticket.studenthub.ac
flutter run --dart-define=SERVER_URL=https://<another server>
flutter test
flutter analyze
```

Plug in an Android phone with USB debugging on, or start an emulator, before `flutter run`.

## Brand

Logos in `assets/branding/` and the colours in `lib/core/theme/brand_colors.dart` are taken unchanged from the web
app. The accent is the server's **Application colour** setting (default navy `#14234b`), read at start-up.
