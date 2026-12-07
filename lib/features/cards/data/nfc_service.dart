import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum NfcAvailability { available, disabled, unsupported, unavailable, bridgeUnavailable }

/// Read-only card interface. A UID alone is not a balance or credential.
class NfcService {
  const NfcService();
  static const channel = MethodChannel('moneyflow/nfc');
  bool get supportedPlatform => !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<NfcAvailability> availability() async {
    if (!supportedPlatform) { return NfcAvailability.unsupported; }
    try {
      return switch (await channel.invokeMethod<String>('status')) {
        'available' => NfcAvailability.available,
        'disabled' => NfcAvailability.disabled,
        'unsupported' => NfcAvailability.unsupported,
        _ => NfcAvailability.unavailable,
      };
    } on PlatformException {
      return NfcAvailability.unavailable;
    } on MissingPluginException {
      return NfcAvailability.bridgeUnavailable;
    }
  }

  Future<String> scan({bool english = false}) async {
    if (!supportedPlatform) {
      throw UnsupportedError('NFC scanning requires a compatible Android or iOS device.');
    }
    final value = await channel.invokeMethod<String>('scan', {'english': english});
    if (value == null || !RegExp(r'^[a-f0-9]{64}$').hasMatch(value)) {
      throw StateError('Unrecognized tag identifier.');
    }
    return value;
  }

  static const balanceIssuers = {'Mandiri e-money', 'BCA Flazz', 'BRI Brizzi', 'BNI TapCash'};
  bool supportsBalance(String issuer) => supportedPlatform &&
    (defaultTargetPlatform == TargetPlatform.android ? balanceIssuers.contains(issuer) : issuer == 'Mandiri e-money');
  Future<NfcBalanceReading> readBalance({required String issuer, bool english = false}) async {
    if (!supportsBalance(issuer)) {
      throw UnsupportedError('This card balance reader is not supported.');
    }
    final data = await channel.invokeMapMethod<String, dynamic>('readBalance',
      {'issuer': issuer, 'english': english});
    return NfcBalanceReading.fromNative(data, issuer: issuer);
  }

  /// Opens Android's NFC settings; the user remains in control of the switch.
  Future<void> openSettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError('NFC settings are only available on Android.');
    }
    await channel.invokeMethod<void>('openSettings');
  }

  Future<void> cancel() async {
    if (supportedPlatform) {
      await channel.invokeMethod<void>('cancel');
    }
  }
}

class NfcBalanceReading {
  const NfcBalanceReading({required this.fingerprint, required this.issuer, required this.balance});
  final String fingerprint, issuer;
  final int balance;
  factory NfcBalanceReading.fromNative(Map<String, dynamic>? data, {required String issuer}) {
    final fingerprint = data?['fingerprint'];
    final amount = data?['balance'];
    if (data?['issuer'] != issuer || !NfcService.balanceIssuers.contains(issuer) ||
        fingerprint is! String || !RegExp(r'^[a-f0-9]{64}$').hasMatch(fingerprint) ||
        amount is! int || amount < 0 || amount > 2000000) {
      throw StateError('Invalid or unreadable card balance.');
    }
    return NfcBalanceReading(fingerprint: fingerprint, issuer: issuer, balance: amount);
  }
}
