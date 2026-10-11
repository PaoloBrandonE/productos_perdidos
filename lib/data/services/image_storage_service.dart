/// Shared image storage boundary; object paths belong to publications.
abstract interface class ImageStorageService {
  Future<String> upload(String path, List<int> bytes, String contentType);
  Future<void> delete(String path);
  Future<Uri> resolveUrl(String path);
}
