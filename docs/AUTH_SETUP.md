# Firebase authentication

MoneyFlow uses the existing Firebase project `moneyfliow` and Firebase UID as the owner of the ledger. Email/password remains available. Google is a separate sign-in method, not the user's Gmail password. Do not delete accounts, change project IDs or copy transactions to a different UID to work around login issues.

## Web preview
1. Open Firebase Console > Authentication > Sign-in method, and enable Google. Set the support email and save.
2. Authentication > Settings > Authorized domains: include localhost for local Flutter preview, if absent.
3. Run `flutter pub get`, then `flutter run -d chrome --web-port=8081`.
4. Select Lanjutkan dengan Google. Allow the Firebase sign-in popup. Confirm the existing account UID is the same before expecting the same ledger.

## Android
Run `cd android; .\gradlew.bat signingReport` in PowerShell, then register the appropriate debug/release SHA-1 (and SHA-256) under the existing Android app in Firebase Project settings. Download the updated google-services.json to android/app/google-services.json, then rebuild. Do not invent fingerprints or change applicationId.

## iOS
Create or configure the OAuth client for the existing iOS bundle. Use CLIENT_ID and REVERSED_CLIENT_ID from the refreshed Firebase iOS config to configure GIDClientID and the URL scheme in Runner/Info.plist, following the official plugin instructions. The button remains disabled on iOS until configured and built with `--dart-define=MONEYFLOW_IOS_GOOGLE_ENABLED=true`. Review App Store login requirements before distribution.

## Windows
The official google_sign_in plugin does not support Windows. Email/password continues to work on Windows; Google login is not offered there. No embedded Google password, bypass, or fabricated session is used.

## Tests
Run flutter analyze and flutter test, then test Google sign-in with a real account on the configured platforms. CI cannot verify console configuration or an actual user session. Existing UID and ledger access should be checked after sign-in.

References: https://firebase.google.com/docs/auth/flutter/federated-auth and https://pub.dev/packages/google_sign_in_ios.

## Recovery UI and Android diagnostics
Password reset has a dedicated view with inline success/error state. A successful Firebase request is not coupled to a snackbar. Unknown email addresses receive the same public response. Google setup errors are distinguished from canceled/interrupted sign-ins. The committed Android JSON currently has a web client but no Android SHA-specific OAuth entry. Register the fingerprint of the actual installed APK and refresh the config; source changes alone cannot complete that server-side setup. If automatic web client detection is unavailable, set the public web OAuth client ID with --dart-define=MONEYFLOW_GOOGLE_WEB_CLIENT_ID=... (never a client secret). The Android Gradle plugin is patched to 9.3.2 for the JDK 17 lint crash; lint remains enabled.
