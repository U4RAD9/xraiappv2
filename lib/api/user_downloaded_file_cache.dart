import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserDownloadedFileCache {
  static const _filePathsKey = 'xrai_user_downloaded_file_paths_v1';
  static const _downloadExtensions = {
    '.pdf',
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.dcm',
  };

  static Future<void> record(File file) async {
    final preferences = await SharedPreferences.getInstance();
    final paths = preferences.getStringList(_filePathsKey) ?? [];
    if (paths.contains(file.path)) return;
    paths.add(file.path);
    final saved = await preferences.setStringList(_filePathsKey, paths);
    if (!saved) {
      if (await file.exists()) await file.delete();
      throw StateError('The downloaded file could not be tracked for logout.');
    }
  }

  static Future<void> clear({
    Future<Directory> Function()? directoryProvider,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final paths = preferences.getStringList(_filePathsKey) ?? [];
    Object? failure;
    StackTrace? failureStack;
    for (final path in paths) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } on FileSystemException catch (error, stackTrace) {
        failure ??= error;
        failureStack ??= stackTrace;
      }
    }
    final documentsDirectory =
        await (directoryProvider ?? getApplicationDocumentsDirectory)();
    await for (final entity in documentsDirectory.list(followLinks: false)) {
      if (entity is! File ||
          !_downloadExtensions.contains(_extension(entity.path))) {
        continue;
      }
      try {
        await entity.delete();
      } on FileSystemException catch (error, stackTrace) {
        failure ??= error;
        failureStack ??= stackTrace;
      }
    }
    if (failure != null) {
      Error.throwWithStackTrace(failure, failureStack!);
    }
    await preferences.remove(_filePathsKey);
  }

  static String _extension(String path) {
    final normalized = path.toLowerCase();
    final separator = normalized.lastIndexOf(Platform.pathSeparator);
    final dot = normalized.lastIndexOf('.');
    return dot > separator ? normalized.substring(dot) : '';
  }
}
