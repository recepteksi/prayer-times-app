/// Downloaded recitations on the device: `<filesDir>/quran_voices/<reciter>/<name>`.
/// The web version has none (the browser streams and caches by itself).
///
/// [list] gives the files already downloaded for a reciter with their sizes,
/// [delete] takes one away; [bytes] is the
/// space they take; [download] fetches a URL to a temporary file, checks
/// `expectedBytes` when given, then renames it, and throws on any failure;
/// the caller guards it and calls [discard], so half a file is never kept.
/// [reciters] are the reciters with a folder on the device.
abstract interface class VoiceFilesInterface {
  Map<String, int> list(String reciter);

  String path(String reciter, String name);

  int bytes(String reciter);

  Future<void> download(
    Uri url,
    String reciter,
    String name, {
    int? expectedBytes,
    void Function(int received, int? total)? progress,
  });

  void discard(String reciter, String name);

  void delete(String reciter, String name);

  void deleteAll(String reciter);

  Set<String> reciters();
}
