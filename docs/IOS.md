# MoneyFlow iPhone / iPad

The same Flutter UI, wallet catalog, creator credit and Cloudflare opt-in are used on iOS. The project targets iOS 15.0 or later (the iPhone 15 is supported by that deployment target). Keep the existing bundle identifier `com.example.moneyflow` until the owner provisions a permanent identifier and matching Firebase app.

## Icon and launch screen

The 1024 × 1024 opaque RGB app icon is committed, matches the shared MoneyFlow master PNG, and uses a single-size universal iOS asset catalog. Xcode 14+ generates the necessary device-size variants. The native launch screen uses the same original ledger-fold mark on solid navy (#14264A) with 1x/2x/3x images. CI validates PNG checksums, decoded dimensions, color format and source equality. Do not regenerate iOS icons from an outdated image; update the master and iOS icon together. Older Android raster and web PWA icons may still need regeneration separately.

## GitHub builds

- MoneyFlow iOS Build Check: debug simulator app, no device signing. This is not an installable iPhone IPA.
- MoneyFlow iPhone IPA (unsigned): release arm64 device build, packages Payload/Runner.app into moneyflow-unsigned.ipa and uploads the artifact. It runs on the development branch when app/iOS/assets/config files change, and can also be run manually.
- An unsigned IPA cannot be installed directly on an iPhone. It requires valid Apple signing/provisioning. A signed TestFlight/App Store build requires the appropriate Apple Developer account, distribution setup and Firebase configuration. Do not commit certificates, provisioning credentials, passwords or Apple account secrets.
- On macOS with Xcode, configure the Runner signing team and a registered device; run `flutter pub get`, then `flutter run -d <device-id>`. For distribution, configure signing before using `flutter build ipa --release`. Windows cannot run Xcode or build iOS locally; use macOS CI for compilation.
- Existing email/password Firebase flow is retained. Google Sign-In on iOS still requires the registered iOS OAuth client and reversed URL scheme; do not set MONEYFLOW_IOS_GOOGLE_ENABLED until configured and tested. Android-only NFC is not implemented on iOS. Cloud AI needs authenticated Firebase, a deployed Worker, and explicit activation.

## Release checks

Verify actual simulator and physical iPhone renders, navigation, input/keyboard, safe area, swipe, card picker, blur performance, email sign-in, and AI connectivity. A successful unsigned build does not demonstrate physical-device installation, signed distribution, or live Firebase/Worker operation.

## Personal iPhone install from Windows
Download the successful `MoneyFlow-iPhone-unsigned-IPA` artifact from GitHub Actions and extract `moneyflow-unsigned.ipa`. Use Sideloadly from https://sideloadly.io/ (follow its Windows iTunes/iCloud prerequisites). Connect the iPhone by USB, trust the computer, load the IPA and sign with your own Apple account. Enable Developer Mode if prompted and trust the developer profile in Settings > General > VPN & Device Management when required. A free Apple account generally requires renewing the app after seven days. Preserve the same signing account and bundle identifier when updating, and back up data first. Signing and entitlement compatibility must be tested on the device; this build is not an App Store or TestFlight distribution.

## r23 direct download
For the requested r23 prerelease, the Android workflow calls the unsigned device build and publishes the APK and IPA together under [GitHub Releases](https://github.com/KahfiFauzan/MoneyFlow/releases) only after both jobs succeed. Download `moneyflow-unsigned.ipa` directly from Assets; no artifact ZIP extraction is needed for that release. The artifact fallback still uses a ZIP. Preserve your previous signing account and bundle identifier when updating through Sideloadly.
