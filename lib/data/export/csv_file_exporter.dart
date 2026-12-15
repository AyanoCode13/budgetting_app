import 'dart:convert';

import 'package:share_plus/share_plus.dart';

/// Opens the platform share sheet with a text/CSV/JSON attachment.
class CsvFileExporter {
  Future<void> shareCsv({
    required String csv,
    required String fileStem,
    String? subject,
  }) {
    return shareTextFile(
      contents: csv,
      fileName: '$fileStem.csv',
      mimeType: 'text/csv',
      subject: subject ?? fileStem,
    );
  }

  Future<void> shareJson({
    required String json,
    required String fileStem,
    String? subject,
  }) {
    return shareTextFile(
      contents: json,
      fileName: '$fileStem.json',
      mimeType: 'application/json',
      subject: subject ?? fileStem,
    );
  }

  Future<void> shareTextFile({
    required String contents,
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    final file = XFile.fromData(
      utf8.encode(contents),
      mimeType: mimeType,
      name: fileName,
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        subject: subject ?? fileName,
        title: fileName,
        downloadFallbackEnabled: true,
      ),
    );
  }
}
