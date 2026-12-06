import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum NfcAvailability { available, disabled, unsupported, unavailable }

/// Tag identification only; a UID is not a verified balance or credential.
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
      return NfcAvailability.unavailable;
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

  Future<void> cancel() async {
    if (supportedPlatform) {
      await channel.invokeMethod<void>('cancel');
    }
  }
}
