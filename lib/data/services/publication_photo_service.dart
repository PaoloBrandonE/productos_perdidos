import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'base64_image_service.dart';

/// Native camera/gallery bridge. Recovered photos require explicit confirmation.
class PublicationPhotoService {
  PublicationPhotoService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();
  static final instance = PublicationPhotoService();
  final ImagePicker _picker;
  String? recovered;
  bool recoveryFailed = false;

  Future<String> encodeFile(XFile file) async {
    if (await file.length() > Base64ImageService.maxInputBytes) {
      throw const FormatException('Elige una imagen de hasta 5 MB.');
    }
    return Base64ImageService.encode(await file.readAsBytes());
  }

  Future<String?> pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      requestFullMetadata: false,
    );
    return file == null ? null : encodeFile(file);
  }

  Future<void> recoverPending() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final response = await _picker.retrieveLostData();
      if (response.isEmpty) return;
      if (response.exception != null) throw response.exception!;
      final files = response.files;
      final file = files != null && files.isNotEmpty
          ? files.first
          : response.file;
      if (file != null) recovered = await encodeFile(file);
    } catch (_) {
      recoveryFailed = true;
    }
  }

  String? takeRecovered() {
    final result = recovered;
    clearRecovery();
    return result;
  }

  void clearRecovery() {
    recovered = null;
    recoveryFailed = false;
  }
}
