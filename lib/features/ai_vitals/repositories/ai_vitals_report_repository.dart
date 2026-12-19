import 'dart:convert';
import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:xraiappv2/features/ai_vitals/models/ai_vitals_report.dart';

abstract interface class AiVitalsReportRepository {
  Future<File> saveAndOpen(AiVitalsReport report);
}

class LocalAiVitalsReportRepository implements AiVitalsReportRepository {
  LocalAiVitalsReportRepository({
    Future<Directory> Function()? documentsDirectoryProvider,
    Future<OpenResult> Function(String filePath)? openFile,
  }) : _documentsDirectoryProvider =
           documentsDirectoryProvider ?? getApplicationDocumentsDirectory,
       _openFile =
           openFile ??
           ((filePath) => OpenFilex.open(filePath, type: 'application/pdf'));

  static final RegExp _invalidFilenameCharacters = RegExp(
    r'[<>:"/\\|?*\x00-\x1F]',
  );
  static final RegExp _leadingDotsAndSpaces = RegExp(r'^[. ]+');
  static final RegExp _trailingDotsAndSpaces = RegExp(r'[. ]+$');
  static final RegExp _reservedWindowsFilename = RegExp(
    r'^(?:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)',
    caseSensitive: false,
  );

  final Future<Directory> Function() _documentsDirectoryProvider;
  final Future<OpenResult> Function(String filePath) _openFile;

  @override
  Future<File> saveAndOpen(AiVitalsReport report) async {
    final directory = await _documentsDirectoryProvider();
    final filename = _safeFilename(report.reportFilename);
    final file = File('${directory.path}${Platform.pathSeparator}$filename');
    final bytes = base64.decode(report.reportPdfBase64);

    await file.writeAsBytes(bytes, flush: true);
    final result = await _openFile(file.path);
    if (result.type != ResultType.done) {
      throw const AiVitalsReportOpenException();
    }
    return file;
  }

  static String _safeFilename(String candidate) {
    var filename = candidate
        .replaceAll(_invalidFilenameCharacters, '_')
        .replaceAll(_leadingDotsAndSpaces, '')
        .replaceAll(_trailingDotsAndSpaces, '');
    if (filename.isEmpty) {
      throw const FormatException('Report filename is invalid.');
    }

    if (_reservedWindowsFilename.hasMatch(filename)) {
      filename = 'report_$filename';
    }
    if (!filename.toLowerCase().endsWith('.pdf')) {
      filename = '$filename.pdf';
    }
    if (filename.length > 255) {
      throw const FormatException('Report filename is too long.');
    }
    return filename;
  }
}

class AiVitalsReportOpenException implements Exception {
  const AiVitalsReportOpenException();
}
