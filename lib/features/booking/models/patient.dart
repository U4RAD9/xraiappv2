import 'package:xraiappv2/api/models/patient.dart' as api;

enum PatientProfileFlow { booking, addNewPatient, editPatient, aiVitals }

class Patient {
  const Patient({
    required this.id,
    required this.name,
    this.gender,
    this.age,
    this.mobileNumber,
    this.homeAddress,
    this.pinCode,
    this.emailAddress,
  });

  final String id;
  final String name;
  final String? gender;
  final int? age;
  final String? mobileNumber;
  final String? homeAddress;
  final String? pinCode;
  final String? emailAddress;

  factory Patient.fromApi(api.Patient patient) => Patient(
    id: patient.patientId,
    name: patient.patientName,
    gender: switch (patient.gender.toUpperCase()) {
      'MALE' => 'Male',
      'FEMALE' => 'Female',
      'OTHER' => 'Others',
      _ => patient.gender,
    },
    age: patient.age,
    mobileNumber: patient.alternateMobileNumber,
    homeAddress: patient.address,
    pinCode: patient.pin,
    emailAddress: patient.email,
  );
}
