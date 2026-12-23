import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:campus_lost_found/app/access_policy.dart';
import 'package:campus_lost_found/data/services/base64_image_service.dart';
import 'package:campus_lost_found/data/repositories/firestore_publication_repository.dart';
import 'package:campus_lost_found/domain/models/publication.dart';

void main() {
  test('Private routes require sign in; public details remain accessible', () {
    for (final path in [
      '/user/profile',
      '/user/history',
      '/user/publications/new',
      '/user/publications/id/edit',
      '/admin/moderation',
    ]) {
      final redirect = protectedRedirect(
        uri: Uri.parse(path),
        signedIn: false,
        admin: false,
      )!;
      expect(Uri.parse(redirect).path, '/auth/login');
      expect(Uri.parse(redirect).queryParameters['next'], path);
    }
    expect(
      protectedRedirect(
        uri: Uri.parse('/user/publications/id'),
        signedIn: false,
        admin: false,
      ),
      isNull,
    );
  });
  test('Administrator routes require administrator role', () {
    expect(
      protectedRedirect(
        uri: Uri.parse('/admin/statistics'),
        signedIn: true,
        admin: false,
      ),
      '/user/profile?access=denied',
    );
    expect(
      protectedRedirect(
        uri: Uri.parse('/admin/statistics'),
        signedIn: true,
        admin: true,
      ),
      isNull,
    );
  });
  test('Small image remains small, converts to bounded JPEG base64', () {
    final source = img.Image(width: 30, height: 20);
    img.fill(source, color: img.ColorRgb8(10, 20, 30));
    final encoded = Base64ImageService.encode(
      Uint8List.fromList(img.encodePng(source)),
    );
    final bytes = base64Decode(encoded);
    final decoded = img.decodeJpg(bytes)!;
    expect(decoded.width, 30);
    expect(decoded.height, 20);
    expect(bytes.length, lessThanOrEqualTo(Base64ImageService.maxOutputBytes));
    expect(encoded.length, lessThanOrEqualTo(245760));
  });
  test('Large image is resized without changing its aspect ratio', () {
    final source = img.Image(width: 1600, height: 800);
    final encoded = Base64ImageService.encode(
      Uint8List.fromList(img.encodeJpg(source)),
    );
    final decoded = img.decodeJpg(base64Decode(encoded))!;
    expect(decoded.width, 1024);
    expect(decoded.height, 512);
  });
  test('Invalid and oversized images are rejected', () {
    expect(
      () => Base64ImageService.encode(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
    expect(
      () => Base64ImageService.encode(
        Uint8List(Base64ImageService.maxInputBytes + 1),
      ),
      throwsFormatException,
    );
  });
  test('Firestore mapping preserves every field, status and timestamp', () {
    final original = Publication(
      id: 'test',
      authorId: 'owner',
      title: 'Botella',
      description: 'Objeto de prueba',
      kind: PublicationKind.found,
      status: PublicationStatus.pending,
      createdAt: DateTime.utc(2026, 10, 10),
      place: 'Campus',
      category: 'Otros',
      contact: 'Contacto público',
      imageBase64: 'AAAA',
    );
    final restored = FirestorePublicationRepository.decode(
      original.id,
      FirestorePublicationRepository.encode(original),
    );
    expect(restored.authorId, original.authorId);
    expect(restored.title, original.title);
    expect(restored.description, original.description);
    expect(restored.kind, original.kind);
    expect(restored.status, original.status);
    expect(restored.createdAt.isAtSameMomentAs(original.createdAt), isTrue);
    expect(restored.place, original.place);
    expect(restored.category, original.category);
    expect(restored.contact, original.contact);
    expect(restored.imageBase64, original.imageBase64);
  });
}
