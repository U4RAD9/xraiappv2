import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:xraiappv2/api/models/paginated_response.dart';
import 'package:xraiappv2/api/models/patient.dart' as api;
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';

class SelectPatientViewModel extends ChangeNotifier {
  SelectPatientViewModel({PatientsApiService? patientsApiService})
    : _patientsApiService = patientsApiService ?? PatientsApiService();

  final PatientsApiService _patientsApiService;
  List<Patient> _patients = const [];

  String? _selectedPatientId;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _loadError;
  bool _isDisposed = false;
  String _search = '';
  int _currentPage = 1;
  int _totalPages = 1;
  Timer? _searchTimer;

  List<Patient> get patients => List.unmodifiable(_patients);

  String get search => _search;

  String? get selectedPatientId => _selectedPatientId;

  bool get isLoading => _isLoading;

  bool get isLoadingMore => _isLoadingMore;

  bool get hasNextPage => _currentPage < _totalPages;

  String? get loadError => _loadError;

  Patient? get selectedPatient {
    final selectedId = _selectedPatientId;
    if (selectedId == null) return null;
    for (final patient in _patients) {
      if (patient.id == selectedId) return patient;
    }
    return null;
  }

  bool get canContinue => _selectedPatientId != null;

  Future<void> loadPatients({String? selectPatientId}) async {
    if (_isDisposed) return;
    _isLoading = true;
    _isLoadingMore = false;
    _loadError = null;
    notifyListeners();
    try {
      late final PaginatedResponse<api.Patient> response;
      try {
        response = await _patientsApiService.listPatients(
          page: 1,
          search: _search,
        );
      } on Object {
        if (!_isDisposed) _loadError = 'Unable to load patients. Please retry.';
        return;
      }
      if (_isDisposed) return;
      try {
        _applyPage(response, replace: true);
        if (selectPatientId != null &&
            _patients.any((patient) => patient.id == selectPatientId)) {
          _selectedPatientId = selectPatientId;
        } else if (!_patients.any(
          (patient) => patient.id == _selectedPatientId,
        )) {
          _selectedPatientId = null;
        }
      } on Object catch (error) {
        if (kDebugMode) {
          await _patientsApiService.debugLogPatientListFailure(
            error,
            page: 1,
            search: _search,
            stage: 'viewmodel-apply',
          );
        }
        if (!_isDisposed) _loadError = 'Unable to load patients. Please retry.';
      }
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadNextPage() async {
    if (_isDisposed || _isLoading || _isLoadingMore || !hasNextPage) {
      return;
    }
    _isLoadingMore = true;
    _loadError = null;
    notifyListeners();
    try {
      final page = _currentPage + 1;
      late final PaginatedResponse<api.Patient> response;
      try {
        response = await _patientsApiService.listPatients(
          page: page,
          search: _search,
        );
      } on Object {
        if (!_isDisposed) {
          _loadError = 'Unable to load more patients. Please retry.';
        }
        return;
      }
      if (_isDisposed) return;
      try {
        _applyPage(response, replace: false);
      } on Object catch (error) {
        if (kDebugMode) {
          await _patientsApiService.debugLogPatientListFailure(
            error,
            page: page,
            search: _search,
            stage: 'viewmodel-apply',
          );
        }
        if (!_isDisposed) {
          _loadError = 'Unable to load more patients. Please retry.';
        }
      }
    } finally {
      if (!_isDisposed) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  void updateSearch(String value) {
    _search = value.trim();
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 400), () {
      if (!_isDisposed) loadPatients();
    });
    notifyListeners();
  }

  void selectPatient(Patient patient) {
    if (_isDisposed) return;
    if (!_patients.any((candidate) => candidate.id == patient.id)) return;
    if (_selectedPatientId == patient.id) return;
    _selectedPatientId = patient.id;
    notifyListeners();
  }

  void _applyPage(
    PaginatedResponse<api.Patient> response, {
    required bool replace,
  }) {
    final patients = response.results.map(Patient.fromApi).toList();
    _patients = replace ? patients : [..._patients, ...patients];
    _currentPage = response.currentPage;
    _totalPages = response.totalPages;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
