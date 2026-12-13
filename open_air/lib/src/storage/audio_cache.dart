abstract class AudioCache {
  Future<void> init();

  Future<bool> exists(String id);

  Future<void> download(
    String id,
    Uri url,
    void Function(double progress) onProgress,
  );

  Future<Uri> playbackUri(String id);

  Future<void> delete(String id);
}
