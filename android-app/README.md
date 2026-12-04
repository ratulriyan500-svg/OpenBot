# OpenBot Android app

A minimal WebView wrapper for OpenBot, built the same way as the OpenManus Android app in ratulriyan500-svg/OpenManus (`android-app/` + `.github/workflows/build-apk.yml`).

- App name: **OpenBot** (`com.ratul.openbot`)
- Opens https://sturdy-potato-4g5x7pw5w5fq9j4-3001.app.github.dev/ in a full-screen WebView
- JavaScript and DOM storage enabled; cookies (including third-party) enabled
- The WebView user-agent is set to a current Chrome mobile user-agent string, so Google sign-in inside the app is not blocked as an embedded browser
- Debug-signed APK, built by GitHub Actions (`.github/workflows/build-apk.yml`): JDK 17, Gradle 8.9, `./gradlew assembleDebug`

## Build

Pushing a change under `android-app/` (or running the workflow manually) builds the APK and publishes it to the `app-v1.0` release as `app-debug.apk`.

Download: https://github.com/ratulriyan500-svg/OpenBot/releases/download/app-v1.0/app-debug.apk
