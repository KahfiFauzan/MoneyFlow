# Android launcher artwork

The Android 8+ adaptive icon uses an original two-layer folded ledger mark, rather than the old MF monogram. The vector is stored in drawable/moneyflow_launcher_mark.xml; its navy background is defined in values/colors.xml. The design source is assets/images/moneyflow_android_mark.svg. Samsung S23 uses the adaptive icon.

Do not run flutter_launcher_icons blindly: the existing legacy PNG sources still represent the old mark, and icon regeneration would replace the adaptive configuration. Android pre-26, iOS, desktop and web launcher images are not changed in this iteration. The in-app identity remains the text wordmark. Review the new mark on-device before replacing the remaining native assets.
