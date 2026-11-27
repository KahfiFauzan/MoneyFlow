MoneyFlow iOS GitHub Actions workflow

Copy .github/workflows/ios-check.yml into the root of your Flutter MoneyFlow repository.

Before pushing:
1. Make sure ios/ project files exist and are committed.
2. Include lib/firebase_options.dart (Firebase config has non-secret identifiers, but do not commit secrets).
3. Include assets/images/moneyflow_logo.png and pubspec.lock.
4. Ensure .gitignore excludes build/, .dart_tool/, and credentials.

Commands in PowerShell (from E:\moneyflow flutter\moneyflow):
  flutter create --platforms=ios .  (ONLY if ios/ folder is missing)
  flutter pub get
  git add .
  git commit -m "Add MoneyFlow iOS build workflow"
  git push origin main

GitHub Actions -> MoneyFlow iOS Build Check -> Run workflow.

IMPORTANT: Runner.app output is for iOS Simulator only. It CANNOT be installed on a real iPhone. For TestFlight, you need an Apple Developer Program membership, signing certificates/provisioning, App Store Connect configuration, an iOS distribution build, and upload to TestFlight.
