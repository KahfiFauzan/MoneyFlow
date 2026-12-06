# Android update

Version 0.2.0 uses applicationId com.example.moneyflow, versionCode 2 and debug signing. Version 0.3.0 uses the same application ID and versionCode 3. The Firebase project and existing ledger collections are preserved.

An in-place update additionally requires the same signing certificate as the installed app. CI debug signing keys are not stable between runners. A CI APK is a test artifact, not an established upgrade package.

Use the computer and debug keystore that signed the installed APK. Do not delete the existing application or its data to force an update.

```powershell
git switch moneyflow-v3-refactor
git pull --ff-only origin moneyflow-v3-refactor
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter devices
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Use the actual Android device ID with adb -s if multiple devices are connected. If adb is not in PATH, use the Android SDK platform-tools adb executable. INSTALL_FAILED_UPDATE_INCOMPATIBLE indicates the signing keys differ. Stop and recover the original signing key rather than uninstalling the existing app. If the installed version has a higher version code, do not force a downgrade.

Google sign-in may require enabling Google in Firebase and registering the installed APK signing fingerprint. See AUTH_SETUP.md. Verify the original account UID and ledger after upgrading.

If Gradle reports HTTP 429 while downloading Maven artifacts, retry after repository throttling clears; do not delete the debug keystore or dependency caches. CI retries only this transient download error.
