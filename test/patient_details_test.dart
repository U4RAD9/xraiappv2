import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/auth/models/registration_verification.dart';
import 'package:xraiappv2/features/auth/viewmodels/patient_details_view_model.dart';
import 'package:xraiappv2/features/auth/views/pages/enter_patient_details_page.dart';
import 'helpers/fake_auth_services.dart';

void main() {
  test(
    'patient creation retries validate details without repeating signup',
    () async {
      final authApiService = FakeAuthApiService();
      final patientsApiService = FakePatientsApiService(
        failureMessage: 'Patient save failed.',
      );
      final viewModel = PatientDetailsViewModel(
        registration: const RegistrationVerification(
          mobile: '9876543210',
          otp: '012345',
          verificationToken: 'verification-token',
        ),
        authApiService: authApiService,
        patientsApiService: patientsApiService,
      );
      addTearDown(viewModel.dispose);

      viewModel.fullNameController.text = 'Anita Rao';
      viewModel.ageController.text = '32';
      viewModel.mpinController.text = '1234';
      viewModel.confirmMpinController.text = '1234';
      viewModel.mobileNumberController.text = '9876543210';
      viewModel.homeAddressController.text = '12 Lake Road';
      viewModel.pinCodeController.text = '560001';
      viewModel.updateGender('Female');
      for (final consent in ['a', 'b', 'c', 'd', 'e']) {
        viewModel.updateConsent(consent, true);
      }

      expect(await viewModel.submitSignup(), isFalse);
      expect(authApiService.signupRequests, 1);
      expect(authApiService.loginRequests, 1);

      viewModel.homeAddressController.clear();
      expect(await viewModel.submitSignup(), isFalse);
      expect(viewModel.errors['homeAddress'], 'Enter the home address.');
      expect(patientsApiService.addPatientRequests, 1);

      viewModel.homeAddressController.text = '12 Lake Road';
      patientsApiService.failureMessage = null;
      expect(await viewModel.submitSignup(), isTrue);
      expect(authApiService.signupRequests, 1);
      expect(authApiService.loginRequests, 1);
      expect(patientsApiService.addPatientRequests, 2);
    },
  );

  testWidgets('patient details validates before opening the dashboard', (
    tester,
  ) async {
    final authApiService = FakeAuthApiService();
    final patientsApiService = FakePatientsApiService();
    await tester.pumpWidget(
      MaterialApp(
        home: EnterPatientDetailsPage(
          registration: const RegistrationVerification(
            mobile: '9876543210',
            otp: '000000',
            verificationToken: 'verification-token',
          ),
          authApiService: authApiService,
          patientsApiService: patientsApiService,
        ),
        routes: {
          AppRoutes.dashboard: (_) =>
              const Scaffold(body: Text('Existing dashboard')),
        },
      ),
    );

    await tester.tap(find.byKey(const ValueKey('patient-details-continue')));
    await tester.pump();
    expect(find.text('Enter the patient name.'), findsOneWidget);
    expect(find.text('Select a gender.'), findsOneWidget);
    expect(find.text('Enter an age from 1 to 125.'), findsOneWidget);
    expect(find.text('Enter an MPIN.'), findsOneWidget);
    expect(
      find.text('Accept all required consent items to continue.'),
      findsOneWidget,
    );

    Future<void> enterField(String key, String value) async {
      final field = find.byKey(ValueKey(key));
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }

    await enterField('patient-full-name', 'Anita Rao');
    await enterField('patient-age', '126');
    final femaleOption = find.byKey(const ValueKey('patient-gender-Female'));
    await tester.ensureVisible(femaleOption);
    await tester.tap(femaleOption);
    await enterField('patient-mobile-number', '987654321');
    await enterField('patient-address', '12 Lake Road');
    await enterField('patient-pin-code', '56000');
    await enterField('patient-email-address', 'not-an-email');
    await enterField('signup-mpin', '1234');
    await enterField('signup-confirm-mpin', '1235');

    await tester.ensureVisible(
      find.byKey(const ValueKey('patient-details-continue')),
    );
    await tester.tap(find.byKey(const ValueKey('patient-details-continue')));
    await tester.pump();
    expect(find.text('Enter an age from 1 to 125.'), findsOneWidget);
    expect(find.text('Enter exactly 10 digits.'), findsOneWidget);
    expect(find.text('Enter exactly 6 digits.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('MPINs do not match.'), findsOneWidget);

    await enterField('patient-age', '1');
    await enterField('patient-mobile-number', '9876543210');
    await enterField('patient-pin-code', '560001');
    await enterField('patient-email-address', 'anita@example.com');
    await enterField('signup-confirm-mpin', '1234');
    for (final consent in ['a', 'b', 'c', 'd', 'e']) {
      final checkbox = find.byKey(ValueKey('required-consent-$consent'));
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pump();
    }

    await tester.ensureVisible(
      find.byKey(const ValueKey('patient-details-continue')),
    );
    await tester.tap(find.byKey(const ValueKey('patient-details-continue')));
    await tester.pumpAndSettle();
    expect(find.text('Existing dashboard'), findsOneWidget);
    expect(authApiService.signupRequests, 1);
    expect(authApiService.loginRequests, 1);
    expect(patientsApiService.addPatientRequests, 1);
    expect(authApiService.lastRequiredConsent, {
      'a': true,
      'b': true,
      'c': true,
      'd': true,
      'e': true,
    });
    expect(authApiService.lastOptionalConsent, {
      'f': false,
      'g': false,
      'h': false,
    });
    expect(patientsApiService.lastPatient?['gender'], 'Female');
  });
}
