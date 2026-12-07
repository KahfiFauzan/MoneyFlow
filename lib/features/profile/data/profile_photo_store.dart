import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bounded local avatar. Original photo and metadata never go to Firebase.
class ProfilePhoto {
  const ProfilePhoto._(this.bytes);
  final Uint8List bytes;
  static const maxBytes = 300000;
  static const maxSourceBytes = 8 * 1024 * 1024;

  static Future<ProfilePhoto> fromImage(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxSourceBytes) {
      throw const FormatException('Foto terlalu besar.');
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    ui.Image? image;
    ui.Image? cropped;
    ui.Picture? picture;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      final width = descriptor.width, height = descriptor.height;
      if (width <= 0 || height <= 0 || width > 16000 || height > 16000) {
        throw const FormatException('Ukuran foto tidak didukung.');
      }
      final scale = math.min(1.0, 512 / math.max(width, height));
      codec = await descriptor.instantiateCodec(
        targetWidth: math.max(1, (width * scale).round()),
        targetHeight: math.max(1, (height * scale).round()),
      );
      image = (await codec.getNextFrame()).image;
      final side = math.min(image.width, image.height).toDouble();
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawImageRect(image, ui.Rect.fromLTWH(
        (image.width-side)/2, (image.height-side)/2, side, side),
        const ui.Rect.fromLTWH(0,0,256,256),
        ui.Paint()..filterQuality=ui.FilterQuality.medium);
      picture = recorder.endRecording();
      cropped = await picture.toImage(256,256);
      final png = await cropped.toByteData(format: ui.ImageByteFormat.png);
      if (png == null || png.lengthInBytes > maxBytes) {
        throw const FormatException('Foto tidak bisa disimpan.');
      }
      return ProfilePhoto._(png.buffer.asUint8List(png.offsetInBytes,png.lengthInBytes));
    } finally {
      cropped?.dispose();
      picture?.dispose();
      image?.dispose();
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  }

  static Future<ProfilePhoto?> pick() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery,
      maxWidth:512,maxHeight:512,imageQuality:85,requestFullMetadata:false);
    if (file == null) { return null; }
    if (await file.length() > maxSourceBytes) {
      throw const FormatException('Foto terlalu besar.');
    }
    return fromImage(await file.readAsBytes());
  }

  /// Only a saved, normalized PNG is accepted from local preferences.
  static ProfilePhoto? decode(String? value) {
    if (value == null || value.length > maxBytes * 2) { return null; }
    try {
      final bytes = base64Decode(value);
      if (bytes.length < 24 || bytes.length > maxBytes ||
          !listEquals(bytes.sublist(0,8), const [137,80,78,71,13,10,26,10])) {
        return null;
      }
      final data=bytes.buffer.asByteData(bytes.offsetInBytes,bytes.lengthInBytes);
      if(data.getUint32(16)!=256 || data.getUint32(20)!=256) { return null; }
      return ProfilePhoto._(bytes);
    } catch (_) { return null; }
  }
}

class ProfilePhotoStore {
  const ProfilePhotoStore(this.accountId);
  final String accountId;
  String get _key => 'moneyflow_profile_photo_v1_${accountId}';

  Future<ProfilePhoto?> load() async {
    final prefs=await SharedPreferences.getInstance();
    return ProfilePhoto.decode(prefs.getString(_key));
  }
  Future<void> save(ProfilePhoto? photo) async {
    final prefs=await SharedPreferences.getInstance();
    final ok=photo==null ? await prefs.remove(_key)
      : await prefs.setString(_key,base64Encode(photo.bytes));
    if(!ok) { throw StateError('Foto gagal disimpan.'); }
  }

  /// Android may recreate the app while the system gallery is open.
  /// Discard interrupted selections rather than save a photo without consent
  /// or attach a recovered file to a different signed-in account.
  static Future<void> discardInterruptedSelection() async {
    if(!kIsWeb && defaultTargetPlatform==TargetPlatform.android) {
      try { await ImagePicker().retrieveLostData(); } catch (_) {}
    }
  }
}
