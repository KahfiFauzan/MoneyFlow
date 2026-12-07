# MoneyFlow NFC

The reader supports foreground read-only tag identification on Android and iOS. Android has **experimental** read-only balance adapters for compatible Mandiri e-money (including alternate applet layouts), BCA Flazz, BRI Brizzi and BNI TapCash. iOS retains the existing experimental Mandiri reader and requires Apple NFC signing. JakCard and other cards remain manual/tag-only; protected or unrecognized generations remain unreadable. See [protocol scope and limitations](MONEYFLOW-EXPERIMENTAL-NFC-BALANCE.md). A UID or successful tag scan does not prove an issuer or balance. A SHA-256 tag identifier is not a payment credential or authentication mechanism. No card writes, top-up, payments, or cloning.

## Device workflow
1. Open NFC & kartu e-money, choose the card issuer, and explicitly start the appropriate scan. Android users can open NFC settings if NFC is disabled.
2. Hold one card still against the back of the Android phone or near the top of the iPhone. A lost connection, communication failure, timeout, unsupported balance protocol, or unavailable permission is reported separately.
3. A valid response first opens a read-only preview with the latest balance, the prior recorded balance (if available), and their signed difference. Close without saving to leave Firestore unchanged. Compare the amount with the issuer's official app.
4. An explicit Save card or Update balance action creates a new card only if no linked record is found, or updates the matching saved card's snapshot. The lookup must succeed before persistence; a failed network lookup is not treated as a new card. Updating an existing card checks its current issuer, link, balance and observation time in a transaction. The operation never writes to the physical card or creates a ledger transaction.
5. Failed readings never replace a recorded balance with zero. A different tag is rejected for a linked card until explicitly unlinked in the manual editor. Changing the issuer requires unlinking.
6. Cancel the session before starting another scan. Manual balance entry remains available when NFC is unavailable.

iOS requires a physical device and a valid signing profile with TAG entitlement and the necessary NFC capability. An unsigned or re-signed IPA may lack that permission. Android and iOS require physical Samsung S23/iPhone 15 and individual card generation tests; mocked bridge tests and native compilation do not prove physical compatibility. Chrome preview never simulates a successful scan.

References: Android NFC adapter and settings documentation (https://developer.android.com/reference/android/nfc/NfcAdapter, https://developer.android.com/reference/android/provider/Settings#ACTION_NFC_SETTINGS); Apple Core NFC error codes (https://developer.apple.com/documentation/corenfc/nfcreadererror-swift.struct/code).

Android diagnostic failures show a non-sensitive stage/status code (e.g. issuer selection or balance response rejection), without the UID, card number or raw APDU payload. If the official reader works and MoneyFlow does not, report only that stage/status and issuer. No account or balance data is uploaded by scanning; only explicitly saved records are stored in Firestore.
