import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/repositories/patient_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'patients persist across repository instances without duplicates',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repository = PatientRepository();
      const patient = Patient(
        id: 'new-patient',
        name: 'Riya Mehta',
        gender: 'Female',
        age: 31,
        mobileNumber: '9876543210',
        homeAddress: '15 Test Road',
        pinCode: '560001',
        emailAddress: 'riya@example.com',
      );

      final savedPatient = await repository.savePatient(patient);
      final loadedPatient = (await PatientRepository().loadPatients()).single;

      expect(loadedPatient.id, savedPatient.id);
      expect(loadedPatient.name, patient.name);
      expect(loadedPatient.gender, patient.gender);
      expect(loadedPatient.age, patient.age);
      expect(loadedPatient.mobileNumber, patient.mobileNumber);
      expect(loadedPatient.homeAddress, patient.homeAddress);
      expect(loadedPatient.pinCode, patient.pinCode);
      expect(loadedPatient.emailAddress, patient.emailAddress);

      final duplicate = await repository.savePatient(
        const Patient(
          id: 'new-patient',
          name: 'Riya Mehta Updated',
          gender: 'Female',
          age: 31,
          mobileNumber: '+91 9876543210',
          homeAddress: '15 Test Road',
          pinCode: '560001',
        ),
      );
      final patients = await repository.loadPatients();

      expect(duplicate.id, savedPatient.id);
      expect(patients, hasLength(1));
      expect(patients.single.name, 'Riya Mehta Updated');
    },
  );
}
