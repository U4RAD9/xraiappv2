import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/api/user_downloaded_file_cache.dart';
import 'package:xraiappv2/features/booking/repositories/patient_repository.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';

class LogoutService {
  LogoutService({
    AuthTokenStore? tokenStorage,
    Future<void> Function()? clearSavedPatients,
    Future<void> Function()? clearDownloadedFiles,
    void Function()? resetInMemoryState,
    this.onLoggedOut,
  }) : _tokenStorage = tokenStorage ?? TokenStorage.shared,
       _clearSavedPatients =
           clearSavedPatients ?? PatientRepository().clearSavedPatients,
       _clearDownloadedFiles =
           clearDownloadedFiles ?? UserDownloadedFileCache.clear,
       _resetInMemoryState =
           resetInMemoryState ?? DashboardViewModel.clearSessionData;

  final AuthTokenStore _tokenStorage;
  final Future<void> Function() _clearSavedPatients;
  final Future<void> Function() _clearDownloadedFiles;
  final void Function() _resetInMemoryState;
  final Future<void> Function({required bool sessionExpired})? onLoggedOut;
  Future<void>? _logoutOperation;

  Future<void> logout({bool sessionExpired = false}) async {
    final activeOperation = _logoutOperation;
    if (activeOperation != null) return activeOperation;

    final operation = _performLogout(sessionExpired: sessionExpired);
    _logoutOperation = operation;
    try {
      await operation;
    } finally {
      _logoutOperation = null;
    }
  }

  Future<void> _performLogout({required bool sessionExpired}) async {
    Object? cleanupError;
    StackTrace? cleanupStack;

    Future<void> attempt(Future<void> Function() action) async {
      try {
        await action();
      } on Object catch (error, stackTrace) {
        cleanupError ??= error;
        cleanupStack ??= stackTrace;
      }
    }

    await attempt(_tokenStorage.clear);
    _resetInMemoryState();
    await attempt(_clearSavedPatients);
    await attempt(_clearDownloadedFiles);
    if (onLoggedOut case final onLoggedOut?) {
      await attempt(() => onLoggedOut(sessionExpired: sessionExpired));
    }

    if (cleanupError case final error?) {
      Error.throwWithStackTrace(error, cleanupStack!);
    }
  }
}
