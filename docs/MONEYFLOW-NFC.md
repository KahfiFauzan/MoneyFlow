# MoneyFlow NFC

The reader supports foreground read-only tag identification on Android and iOS. Compatible Mandiri e-money cards also have an **experimental** balance reader; see [the protocol scope and limitations](MONEYFLOW-EXPERIMENTAL-NFC-BALANCE.md). Flazz, TapCash, BRIZZI, JakCard and other cards currently support manual recording and, when their tag technology is supported, tag identification only. A UID or successful tag scan does not prove an issuer or balance. A SHA-256 tag identifier is not a payment credential or authentication mechanism. No card writes, top-up, payments, or cloning.

## Device workflow
1. Open NFC & kartu e-money, choose the card issuer, and explicitly start the appropriate scan. Android users can open NFC settings if NFC is disabled.
2. Hold one card still against the back of the Android phone or near the top of the iPhone. A lost connection, communication failure, timeout, unsupported balance protocol, or unavailable permission is reported separately.
3. For a valid balance response, compare the amount with the issuer's official app before saving. Failed readings never replace a recorded balance with zero. Linked cards reject a different identifier until explicitly unlinked; change the issuer only after unlinking.
4. Cancel the session before starting another scan. Manual balance entry remains available when NFC is unavailable.

iOS requires a physical device and a valid signing profile with TAG entitlement and the necessary NFC capability. An unsigned or re-signed IPA may lack that permission. Android and iOS require physical Samsung S23/iPhone 15 and individual card generation tests; mocked bridge tests and native compilation do not prove physical compatibility. Chrome preview never simulates a successful scan.

References: Android NFC adapter and settings documentation (https://developer.android.com/reference/android/nfc/NfcAdapter, https://developer.android.com/reference/android/provider/Settings#ACTION_NFC_SETTINGS); Apple Core NFC error codes (https://developer.apple.com/documentation/corenfc/nfcreadererror-swift.struct/code).
