import 'dart:convert';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// MVP-only image transport. At most 180 KiB JPEG / 245760 base64 characters.
abstract final class Base64ImageService {
  static const maxInputBytes = 5 * 1024 * 1024;
  static const maxOutputBytes = 180 * 1024;
  static String encode(Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > maxInputBytes) {
      throw const FormatException('Elige una imagen de hasta 5 MB.');
    }
    final decoder = img.findDecoderForData(bytes);
    if (decoder is! img.JpegDecoder &&
        decoder is! img.PngDecoder &&
        decoder is! img.WebPDecoder) {
      throw const FormatException('Usa una imagen JPEG, PNG o WebP válida.');
    }
    final info = decoder!.startDecode(bytes);
    if (info == null ||
        info.width <= 0 ||
        info.height <= 0 ||
        info.width * info.height > 16000000) {
      throw const FormatException(
        'La imagen debe tener como máximo 16 megapíxeles.',
      );
    }
    var image = decoder.decodeFrame(0);
    if (image == null) {
      throw const FormatException('Usa una imagen JPEG, PNG o WebP válida.');
    }
    image = img.bakeOrientation(image);
    if (image.width > 1024 || image.height > 1024) {
      image = img.copyResize(
        image,
        width: image.width >= image.height ? 1024 : null,
        height: image.height > image.width ? 1024 : null,
        maintainAspect: true,
      );
    } // Copy pixels into a new image to discard EXIF/location and other metadata.
    image = img.Image.fromBytes(
      width: image.width,
      height: image.height,
      bytes: image.getBytes(order: img.ChannelOrder.rgb).buffer,
      numChannels: 3,
    );
    for (final quality in [75, 60, 45]) {
      final output = img.encodeJpg(image, quality: quality);
      if (output.length <= maxOutputBytes) return base64Encode(output);
    }
    image = img.copyResize(
      image,
      width: image.width ~/ 2,
      height: image.height ~/ 2,
    );
    final output = img.encodeJpg(image, quality: 55);
    if (output.length > maxOutputBytes) {
      throw const FormatException(
        'La imagen sigue siendo muy grande. Elige otra.',
      );
    }
    return base64Encode(output);
  }
}
