import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<void> downloadFile(
  String fileName,
  List<int> bytes, {
  required String mimeType,
}) async {
  Directory? directory;

  if (Platform.isAndroid) {
    directory = await getExternalStorageDirectory();
  }

  if (directory == null) {
    directory = await getApplicationDocumentsDirectory();
  }

  final path = '${directory.path}/$fileName';
  final file = File(path);
  await file.writeAsBytes(bytes, flush: true);
}

Future<void> downloadTextFile(String fileName, String content) async {
  return downloadFile(fileName, utf8.encode(content), mimeType: 'text/plain');
}
