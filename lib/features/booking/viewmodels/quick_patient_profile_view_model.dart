import 'package:flutter/foundation.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';

class QuickPatientProfileViewModel extends ChangeNotifier {
  QuickPatientProfileViewModel(
    Patient patient, {
    required this.flow,
    bool isAiVitalsFlow = false,
  }) : _isAiVitalsFlow = isAiVitalsFlow || flow == PatientProfileFlow.aiVitals,
       _patient = patient,
       fullName = flow == PatientProfileFlow.addNewPatient ? '' : patient.name,
       age = flow == PatientProfileFlow.addNewPatient
           ? ''
           : patient.age?.toString() ?? '',
       gender = flow == PatientProfileFlow.addNewPatient
           ? null
           : _displayGender(patient.gender),
       mobileNumber = flow == PatientProfileFlow.addNewPatient
           ? ''
           : _formatMobileForInput(patient.mobileNumber),
       homeAddress = flow == PatientProfileFlow.addNewPatient
           ? ''
           : patient.homeAddress ?? '',
       pinCode = flow == PatientProfileFlow.addNewPatient
           ? ''
           : patient.pinCode ?? '',
       emailAddress = flow == PatientProfileFlow.addNewPatient
           ? ''
           : patient.emailAddress ?? '';

  final Patient _patient;
  final PatientProfileFlow flow;
  final bool _isAiVitalsFlow;
  final Map<String, String> _errors = {};

  String fullName;
  String age;
  String? gender;
  String mobileNumber;
  String homeAddress;
  String pinCode;
  String emailAddress;

  Map<String, String> get errors => Map.unmodifiable(_errors);

  Patient get updatedPatient => Patient(
    id: _patient.id,
    name: fullName.trim(),
    age: int.parse(age.trim()),
    gender: gender,
    mobileNumber: mobileNumber.trim(),
    homeAddress: homeAddress.trim(),
    pinCode: pinCode.trim(),
    emailAddress: emailAddress.trim().isEmpty ? null : emailAddress.trim(),
  );

  void updateFullName(String value) {
    fullName = value;
    _clearError('fullName');
  }

  void updateAge(String value) {
    age = value;
    _clearError('age');
  }

  void updateGender(String value) {
    if (gender == value) return;
    gender = value;
    _clearError('gender');
  }

  void updateMobileNumber(String value) {
    mobileNumber = value;
    _clearError('mobileNumber');
  }

  void updateHomeAddress(String value) {
    homeAddress = value;
    _clearError('homeAddress');
  }

  void updatePinCode(String value) {
    pinCode = value;
    _clearError('pinCode');
  }

  void updateEmailAddress(String value) {
    emailAddress = value;
    _clearError('emailAddress');
  }

  bool validate() {
    _errors
      ..clear()
      ..addAll(_validateFields());
    notifyListeners();
    return _errors.isEmpty;
  }

  void _clearError(String field) {
    if (_errors.remove(field) != null) notifyListeners();
  }

  Map<String, String> _validateFields() {
    final errors = <String, String>{};

    if (fullName.trim().isEmpty) {
      errors['fullName'] = 'Please enter the patient\'s full name.';
    }

    final parsedAge = int.tryParse(age.trim());
    if (parsedAge == null || parsedAge < 1 || parsedAge > 120) {
      errors['age'] = 'Enter an age from 1 to 120 years.';
    }

    if (gender == null || gender!.isEmpty) {
      errors['gender'] = 'Please select a gender.';
    }

    if (!_isAiVitalsFlow) {
      if (!RegExp(r'^\d{10}$').hasMatch(mobileNumber.trim())) {
        errors['mobileNumber'] = 'Enter exactly 10 digits.';
      }

      if (homeAddress.trim().isEmpty) {
        errors['homeAddress'] = 'Please enter the home address.';
      }

      if (!RegExp(r'^\d{6}$').hasMatch(pinCode.trim())) {
        errors['pinCode'] = 'Enter a valid 6-digit PIN code.';
      }

      final trimmedEmail = emailAddress.trim();
      if (trimmedEmail.isNotEmpty &&
          !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmedEmail)) {
        errors['emailAddress'] = 'Enter a valid email address.';
      }
    }

    return errors;
  }

  static String _formatMobileForInput(String? mobileNumber) {
    if (mobileNumber == null) return '';
    final digits = mobileNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return digits.substring(2);
    }
    return digits;
  }

  static String? _displayGender(String? gender) =>
      switch (gender?.trim().toUpperCase()) {
        'MALE' => 'Male',
        'FEMALE' => 'Female',
        'OTHER' || 'OTHERS' => 'Others',
        _ => gender,
      };
}
