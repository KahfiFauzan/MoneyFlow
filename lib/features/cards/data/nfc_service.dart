import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NfcService {
  static const _channel = MethodChannel('moneyflow/nfc');
  bool get supportedPlatform => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  Future<String> scan() async {
    if (!supportedPlatform) throw UnsupportedError('Pemindaian tag saat ini hanya tersedia di Android.');
    final value = await _channel.invokeMethod<String>('scan');
    if (value == null || !RegExp(r'^[a-f0-9]{64}$').hasMatch(value)) {
      throw StateError('Tag tidak dapat dikenali.');
    }
    return value;
  }
  Future<void> cancel() async {
    if (supportedPlatform) await _channel.invokeMethod<void>('cancel');
  }
}
