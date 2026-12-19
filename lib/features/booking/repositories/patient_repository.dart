import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';

class PatientRepository {
  static const storageKey = 'xrai_saved_patients_v1';

  Future<void> clearSavedPatients() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(storageKey);
  }

  Future<List<Patient>> loadPatients() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedPatients = preferences.getString(storageKey);
    if (encodedPatients == null) return [];

    final decoded = jsonDecode(encodedPatients);
    if (decoded is! List) {
      throw const FormatException('Saved patient data must be a list.');
    }

    return decoded.map((value) {
      if (value is! Map<String, dynamic>) {
        throw const FormatException('A saved patient entry is invalid.');
      }
      return _patientFromJson(value);
    }).toList();
  }

  Future<Patient> savePatient(Patient patient) async {
    final preferences = await SharedPreferences.getInstance();
    final patients = await loadPatients();
    final phone = _normalizedPhone(patient.mobileNumber);
    final existingIndex = patients.indexWhere(
      (savedPatient) =>
          savedPatient.id == patient.id ||
          (phone.isNotEmpty &&
              _normalizedPhone(savedPatient.mobileNumber) == phone),
    );
    final id = existingIndex >= 0
        ? patients[existingIndex].id
        : _newPatientId(patients, patient.id);
    final savedPatient = _withId(patient, id);

    if (existingIndex >= 0) {
      patients[existingIndex] = savedPatient;
    } else {
      patients.insert(0, savedPatient);
    }

    final success = await preferences.setString(
      storageKey,
      jsonEncode(patients.map(_patientToJson).toList()),
    );
    if (!success) {
      throw StateError('The patient could not be saved to local storage.');
    }
    return savedPatient;
  }

  static Map<String, Object?> _patientToJson(Patient patient) => {
    'id': patient.id,
    'name': patient.name,
    'gender': patient.gender,
    'age': patient.age,
    'mobileNumber': patient.mobileNumber,
    'homeAddress': patient.homeAddress,
    'pinCode': patient.pinCode,
    'emailAddress': patient.emailAddress,
  };

  static Patient _patientFromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final age = json['age'];
    if (id is! String || name is! String || (age != null && age is! int)) {
      throw const FormatException('A saved patient entry is invalid.');
    }
    return Patient(
      id: id,
      name: name,
      gender: _optionalString(json, 'gender'),
      age: age as int?,
      mobileNumber: _optionalString(json, 'mobileNumber'),
      homeAddress: _optionalString(json, 'homeAddress'),
      pinCode: _optionalString(json, 'pinCode'),
      emailAddress: _optionalString(json, 'emailAddress'),
    );
  }

  static String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value != null && value is! String) {
      throw FormatException('Saved patient field "$key" is invalid.');
    }
    return value as String?;
  }

  static String _normalizedPhone(String? phone) {
    final digits = phone?.replaceAll(RegExp(r'\D'), '') ?? '';
    return digits.length == 12 && digits.startsWith('91')
        ? digits.substring(2)
        : digits;
  }

  static Patient _withId(Patient patient, String id) => Patient(
    id: id,
    name: patient.name,
    gender: patient.gender,
    age: patient.age,
    mobileNumber: patient.mobileNumber,
    homeAddress: patient.homeAddress,
    pinCode: patient.pinCode,
    emailAddress: patient.emailAddress,
  );

  static String _newPatientId(List<Patient> patients, String requestedId) {
    if (requestedId.isNotEmpty && requestedId != 'new-patient') {
      return requestedId;
    }
    final usedIds = patients.map((patient) => patient.id).toSet();
    final idPrefix = 'patient-${DateTime.now().microsecondsSinceEpoch}';
    var id = idPrefix;
    var suffix = 1;
    while (usedIds.contains(id)) {
      id = '$idPrefix-$suffix';
      suffix++;
    }
    return id;
  }
}
