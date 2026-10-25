import 'dart:convert';
import 'dart:html' as html;

Future<void> downloadFile(
  String fileName,
  List<int> bytes, {
  required String mimeType,
}) async {
  final blob = html.Blob([bytes], mimeType);
  final url = html.Url.createObjectUrlFromBlob(blob);

  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();

  html.Url.revokeObjectUrl(url);
}

Future<void> downloadTextFile(String fileName, String content) async {
  return downloadFile(fileName, utf8.encode(content), mimeType: 'text/plain');
}
