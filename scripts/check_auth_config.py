"""Static Firebase/OAuth consistency checks; no live credentials are used."""
import json
import pathlib
import plistlib
import re
import sys

root = pathlib.Path(__file__).resolve().parents[1]
def read(path):
    return (root / path).read_text(encoding="utf-8")

config = json.loads(read("android/app/google-services.json"))
options = read("lib/firebase_options.dart")
package = re.search(r'applicationId\s*=\s*"([^"]+)"', read("android/app/build.gradle.kts")).group(1)
android = next(c for c in config["client"] if c["client_info"]["android_client_info"]["package_name"] == package)
project = config["project_info"]["project_id"]
assert "projectId: '" + project + "'" in options, "Firebase project mismatch"
assert android["client_info"]["mobilesdk_app_id"] in options, "Android app ID mismatch"
web = next(c["client_id"] for c in android.get("oauth_client", []) if c["client_type"] == 3)
ios = plistlib.loads((root / "ios/Runner/Info.plist").read_bytes())
client = re.search(r"iosClientId:\s*'([^']+)'", options).group(1)
assert ios.get("GIDClientID") == client, "iOS OAuth client mismatch"
assert ios.get("GIDServerClientID") == web, "Server OAuth client mismatch"
assert ".".join(reversed(client.split("."))) in [
    scheme for item in ios.get("CFBundleURLTypes", []) for scheme in item.get("CFBundleURLSchemes", [])
], "Missing iOS callback scheme"
assert "iosBundleId: '" + package + "'" in options, "Bundle mismatch"
assert "PRODUCT_BUNDLE_IDENTIFIER = " + package + ";" in read("ios/Runner.xcodeproj/project.pbxproj"), "Xcode bundle mismatch"
native = [c for c in android.get("oauth_client", []) if c["client_type"] == 1
          and c.get("android_info", {}).get("package_name") == package
          and c.get("android_info", {}).get("certificate_hash")]
print("Firebase app IDs, package, iOS client, server client and callback scheme match.")
if not native:
    print("WARNING: Android OAuth certificate client absent. Register actual APK signing SHA-1/SHA-256 in Firebase and refresh google-services.json.")
    if "--require-android-oauth" in sys.argv:
        sys.exit(1)
else:
    print("Android OAuth certificate entry found; actual APK signature and live login still need verification.")
print("Static audit only: live credentials, providers, authorized domains and device sign-in are not proven.")
