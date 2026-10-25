Future<void> downloadFile(
  String fileName,
  List<int> bytes, {
  required String mimeType,
}) async {
  throw UnsupportedError('Cannot download file on this platform');
}

Future<void> downloadTextFile(String fileName, String content) async {
  return downloadFile(fileName, content.codeUnits, mimeType: 'text/plain');
}
