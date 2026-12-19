import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/models/patient.dart' as api;
import 'package:xraiappv2/features/booking/viewmodels/select_patient_view_model.dart';

import 'helpers/fake_auth_services.dart';

void main() {
  testWidgets('patient list paginates and debounces name searches', (
    tester,
  ) async {
    final service = FakePatientsApiService(
      initialPatients: const [
        api.Patient(
          patientId: '1',
          patientName: 'Anita Rao',
          age: 30,
          gender: 'FEMALE',
          address: 'Lake Road',
          pin: '560001',
          alternateMobileNumber: '9876543210',
        ),
        api.Patient(
          patientId: '2',
          patientName: 'Riya Mehta',
          age: 31,
          gender: 'FEMALE',
          address: 'Park Road',
          pin: '560002',
          alternateMobileNumber: '9876543211',
        ),
        api.Patient(
          patientId: '3',
          patientName: 'Kabir Rao',
          age: 35,
          gender: 'MALE',
          address: 'Hill Road',
          pin: '560003',
          alternateMobileNumber: '9876543212',
        ),
      ],
    );
    final viewModel = SelectPatientViewModel(patientsApiService: service);
    addTearDown(viewModel.dispose);

    await viewModel.loadPatients();
    expect(viewModel.patients.length, 2);
    expect(viewModel.hasNextPage, isTrue);

    await viewModel.loadNextPage();
    expect(viewModel.patients.length, 3);
    expect(viewModel.hasNextPage, isFalse);

    viewModel.updateSearch('Riya');
    await tester.pump(const Duration(milliseconds: 399));
    expect(viewModel.patients.length, 3);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();

    expect(viewModel.patients.map((patient) => patient.name), ['Riya Mehta']);
    expect(viewModel.search, 'Riya');
  });
}
