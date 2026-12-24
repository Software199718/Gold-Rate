# Aryan Gold Android app

Native Flutter live-rate screen based on https://aryangold.xyz/Liverates.html.

- Uses the same public HTTPS rate endpoint, polling every 500 ms without overlapping requests.
- Preserves the website's positional row groups: market rows 5–6, products 7 onward, futures 3–4 (zero indexed). The current feed may leave the middle table empty.
- Changed quotes flash for 420 ms. Teal indicates an increase and red a decrease; first and unchanged quotes remain plain. The last received values remain visible with a connection warning on failure.
- Four-color palette: #006A64, #F5C21B, #A11E1E, #FDF4E6. Includes Montserrat and a flat vector recreation of the supplied AG mark.
- Trading and account actions currently show booking-desk contact details; authenticated trading is not connected.

Open the project root in VS Code and press F5 using **Android Emulator (emulator-5554)**. The prelaunch task starts Android and waits for boot.

Or run:

```powershell
cd frontend
flutter pub get
flutter run -d emulator-5554
```

Checks: `flutter analyze`, `flutter test`, `flutter build apk --debug`.
APK: `build/app/outputs/flutter-apk/app-debug.apk`.
