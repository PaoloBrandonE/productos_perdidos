import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:campus_lost_found/data/services/publication_photo_service.dart';

class FakePicker extends ImagePicker {
  XFile? next;
  ImageSource? source;
  bool? fullMetadata;
  LostDataResponse lost = LostDataResponse.empty();
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    this.source = source;
    fullMetadata = requestFullMetadata;
    return next;
  }

  @override
  Future<LostDataResponse> retrieveLostData() async => lost;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  XFile photo() => XFile.fromData(
    Uint8List.fromList(img.encodePng(img.Image(width: 24, height: 24))),
    name: 'test.png',
  );
  test(
    'Camera/gallery preserve source; cancelling does not change a photo',
    () async {
      final picker = FakePicker();
      final service = PublicationPhotoService(picker: picker);
      expect(await service.pick(ImageSource.gallery), isNull);
      picker.next = photo();
      expect(await service.pick(ImageSource.camera), isNotEmpty);
      expect(picker.source, ImageSource.camera);
      expect(picker.fullMetadata, isFalse);
    },
  );
  test(
    'Android lost photo is recovered once and can be discarded on logout',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final picker = FakePicker()..lost = LostDataResponse(files: [photo()]);
      final service = PublicationPhotoService(picker: picker);
      await service.recoverPending();
      expect(service.recovered, isNotEmpty);
      expect(service.takeRecovered(), isNotEmpty);
      expect(service.takeRecovered(), isNull);
      await service.recoverPending();
      service.clearRecovery();
      expect(service.recovered, isNull);
    },
  );
  test(
    'Picker recovery errors never prevent the application from opening',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final picker = FakePicker()
        ..lost = LostDataResponse(
          exception: PlatformException(code: 'camera_access_denied'),
        );
      final service = PublicationPhotoService(picker: picker);
      await service.recoverPending();
      expect(service.recoveryFailed, isTrue);
      expect(service.recovered, isNull);
    },
  );
}
