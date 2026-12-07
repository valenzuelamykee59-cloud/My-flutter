# My-flutter

A Flutter calculator app for web and Android.

## Run locally in VS Code

Install Flutter and the Flutter/Dart VS Code extensions, then open a terminal in
this repository and run:

```powershell
flutter pub get
flutter run -d edge
```

To serve it at a local URL instead:

```powershell
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080
```

Then open http://127.0.0.1:8080.

## Tests

```powershell
flutter test
```

The Android project is included. Running it on Android additionally requires
the Android SDK and an emulator or a USB-debugging device.
