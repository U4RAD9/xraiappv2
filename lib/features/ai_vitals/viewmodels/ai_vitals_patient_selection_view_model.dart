import 'package:flutter/foundation.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/repositories/patient_repository.dart';

class AiVitalsPatientSelectionViewModel extends ChangeNotifier {
  AiVitalsPatientSelectionViewModel({PatientRepository? patientRepository})
    : _patientRepository = patientRepository ?? PatientRepository();

  final PatientRepository _patientRepository;
  List<Patient> _patients = const [];
  String? _selectedPatientId;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  bool _isDisposed = false;

  List<Patient> get patients => List.unmodifiable(_patients);
  String? get selectedPatientId => _selectedPatientId;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Patient? get selectedPatient {
    final selectedId = _selectedPatientId;
    if (selectedId == null) return null;
    for (final patient in _patients) {
      if (patient.id == selectedId) return patient;
    }
    return null;
  }

  Future<void> loadPatients({String? selectPatientId}) async {
    if (_isDisposed) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final patients = await _patientRepository.loadPatients();
      if (_isDisposed) return;
      _patients = patients;
      if (selectPatientId != null &&
          _patients.any((patient) => patient.id == selectPatientId)) {
        _selectedPatientId = selectPatientId;
      } else if (!_patients.any(
        (patient) => patient.id == _selectedPatientId,
      )) {
        _selectedPatientId = null;
      }
    } on StateError catch (error) {
      if (!_isDisposed) {
        _errorMessage = 'Unable to load saved patients: $error';
      }
    } on Exception catch (error) {
      if (!_isDisposed) {
        _errorMessage = 'Unable to load saved patients: $error';
      }
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void selectPatient(Patient patient) {
    if (_isDisposed ||
        !_patients.any((candidate) => candidate.id == patient.id) ||
        _selectedPatientId == patient.id) {
      return;
    }
    _selectedPatientId = patient.id;
    notifyListeners();
  }

  Future<bool> savePatientDetails({
    required Patient patient,
    required int age,
    required String gender,
  }) async {
    if (_isDisposed) return false;
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updatedPatient = Patient(
        id: patient.id,
        name: patient.name,
        age: age,
        gender: gender,
        mobileNumber: patient.mobileNumber,
        homeAddress: patient.homeAddress,
        pinCode: patient.pinCode,
        emailAddress: patient.emailAddress,
      );
      final savedPatient = await _patientRepository.savePatient(updatedPatient);
      if (_isDisposed) return false;
      _patients = await _patientRepository.loadPatients();
      _selectedPatientId = savedPatient.id;
      return true;
    } on StateError catch (error) {
      if (!_isDisposed) {
        _errorMessage = 'Unable to save patient details: $error';
      }
      return false;
    } on Exception catch (error) {
      if (!_isDisposed) {
        _errorMessage = 'Unable to save patient details: $error';
      }
      return false;
    } finally {
      if (!_isDisposed) {
        _isSaving = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
