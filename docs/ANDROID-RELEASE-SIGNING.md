# MoneyFlow Android signing and download safety

APK files are executable installation packages. Chrome, WhatsApp, and Play Protect can warn about uncommon or unverified downloads. Signing is proof of publisher identity and file integrity, not proof of absence of malware. Do not suppress security warnings, rename APKs to evade filtering, or tell users to disable protections. If a specific file is flagged as malware, investigate before distribution. Share the official HTTPS GitHub release page and verification reports rather than forwarding anonymous APK attachments.

## One-time setup (Windows PowerShell)

From the MoneyFlow repository root, fetch main. Install the GitHub CLI if needed (winget install --id GitHub.cli -e), reopen PowerShell, and run gh auth login. Java keytool is provided by a JDK or Android Studio.

```powershell
git switch main
git pull --ff-only origin main
powershell -NoProfile -File .\scripts\setup-android-signing.ps1
```

The script uses the existing private PKCS12 key in %USERPROFILE%\.moneyflow-signing\moneyflow-release.p12 or generates a new RSA key once. Do not create another key for the same app. Keep a secure backup and remember the strong password. It prompts before setting encrypted repository secrets MONEYFLOW_SIGNING_KEYSTORE_BASE64 and MONEYFLOW_SIGNING_PASSWORD, then dispatches the signed Android workflow on main. Neither secret is checked into Git, printed by the script, or embedded in Flutter. The password is entered interactively. The repository owner must authorize GitHub CLI access; protect write access to main and workflow definitions.

The existing r27 preview build remains separate and debug-signed. A new owner-signed release is published under v<version>-signed.<build> only after analyze, Flutter tests, APK signing verification, permission checks and native NFC tests pass. Published binaries are never overwritten. The workflow does not publish an IPA; Apple signing is separate. For subsequent versions bump the pubspec version and manually dispatch MoneyFlow Signed Android Release from main; the same key is reused.

## Verify and migrate

The workflow uses apksigner to verify signatures and confirm the signing certificate matches the configured key, reports APK metadata and permissions, rejects a debuggable APK and selected unexpected high-risk permissions, and publishes SHA-256, certificate fingerprint, and source commit reports. This is a limited build-integrity and permission audit, not a malware scanner. Third-party dependencies and merged manifests must also be reviewed.

Verify downloads on Windows using Get-FileHash -Algorithm SHA256 <path-to-moneyflow.apk> and compare with moneyflow.apk.sha256. For a flagged file, investigate the exact warning and scan it with trusted security tools; avoid uploading confidential builds to public scanners. Public release binaries may be submitted for review under the relevant platform policy.

Android requires a matching signing certificate for normal in-place updates. Existing debug-signed installations can be incompatible with the permanent key, so confirm Firebase synchronization and back up local data before planning a clean migration. Do not uninstall blindly. Keep the package name unchanged. If Google Sign-In or another Firebase integration uses the certificate, register the new SHA-1/SHA-256 fingerprints in the correct Firebase Android app and update the config if Firebase instructs you to.

For broad public distribution, use the official Android developer verification process and consider Google Play testing. Even a properly signed APK may still trigger a file-type or reputation warning in Chrome or WhatsApp.

References:
- https://developer.android.com/studio/publish/app-signing
- https://developer.android.com/tools/apksigner
- https://support.google.com/chrome/answer/6261569
- https://developer.android.com/developer-verification

## r29 combined portfolio release
The owner-requested push marker `[publish-moneyflow-signed-r29]` or manual dispatch on main runs backend checks, the signed Android build, and the reusable unsigned iPhone IPA build. Publication requires all three successful jobs; the signed release includes both binaries and SHA-256 files, plus public Android signature and permission reports. The tag is still `v<version>-signed.<build>` and existing releases are not overwritten. The iOS file is not App Store signed. The Worker deployment remains separate. The permanent Android key and password are reused from GitHub Actions secrets; never regenerate them for updates.

For r30 the explicit release push marker is `[publish-moneyflow-signed-r30]`. The permanent Android certificate is unchanged; the IPA remains unsigned. Previous signed releases are not overwritten.
