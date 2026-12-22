import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/models/patient.dart' as api;
import 'package:xraiappv2/features/auth/viewmodels/registration_view_models.dart';
import 'package:xraiappv2/features/auth/viewmodels/signup_view_model.dart';
import 'package:xraiappv2/features/auth/views/pages/registration_mobile_page.dart';

import 'helpers/fake_auth_services.dart';

const _signupData = SignupFormData(
  mobile: '9876543210',
  password: 'Welcome123',
  fullName: 'Anita Rao',
  email: '',
  gender: 'Female',
  age: 32,
);

void main() {
  test('signup validators reject invalid field values', () {
    final viewModel = SignupFormViewModel(authApiService: FakeAuthApiService());
    addTearDown(viewModel.dispose);

    viewModel.phoneController.text = '123456789';
    viewModel.validateField('mobile');
    expect(viewModel.errors['mobile'], 'Enter a valid 10-digit mobile number');
    viewModel.phoneController.text = '5123456789';
    viewModel.validateField('mobile');
    expect(viewModel.errors['mobile'], 'Enter a valid 10-digit mobile number');

    viewModel.fullNameController.text = '';
    viewModel.validateField('fullName');
    expect(viewModel.errors['fullName'], 'Enter your full name');

    viewModel.emailController.text = 'not-an-email';
    viewModel.validateField('email');
    expect(viewModel.errors['email'], 'Enter a valid email address');

    viewModel.ageController.text = '0';
    viewModel.validateField('age');
    expect(viewModel.errors['age'], 'Enter an age between 1 and 120');
    viewModel.ageController.text = '121';
    viewModel.validateField('age');
    expect(viewModel.errors['age'], 'Enter an age between 1 and 120');

    viewModel.validateField('gender');
    expect(viewModel.errors['gender'], 'Select your gender');
  });

  test(
    'verified signup creates a patient only when the account has none',
    () async {
      final authApiService = FakeAuthApiService();
      final patientsApiService = FakePatientsApiService();
      final viewModel = RegistrationOtpViewModel(
        signupData: _signupData,
        authApiService: authApiService,
        patientsApiService: patientsApiService,
      );
      addTearDown(viewModel.dispose);
      viewModel.otpController.text = '012345';

      expect(await viewModel.verifySignupAndContinue(), isTrue);
      expect(authApiService.signupRequests, 1);
      expect(authApiService.loginRequests, 1);
      expect(patientsApiService.listPatientsRequests, 1);
      expect(patientsApiService.addPatientRequests, 1);
    },
  );

  test('existing patients are not recreated after signup', () async {
    final patientsApiService = FakePatientsApiService(
      initialPatients: const [
        api.Patient(
          patientId: 'patient-existing',
          patientName: 'Anita Rao',
          age: 32,
          gender: 'FEMALE',
          address: '',
          pin: '',
          alternateMobileNumber: '9876543210',
        ),
      ],
    );
    final viewModel = RegistrationOtpViewModel(
      signupData: _signupData,
      authApiService: FakeAuthApiService(),
      patientsApiService: patientsApiService,
    );
    addTearDown(viewModel.dispose);
    viewModel.otpController.text = '012345';

    expect(await viewModel.verifySignupAndContinue(), isTrue);
    expect(patientsApiService.listPatientsRequests, 1);
    expect(patientsApiService.addPatientRequests, 0);
  });

  test(
    'invalid OTP stays on the OTP step and duplicate mobile returns to form',
    () async {
      final invalidOtpAuth = FakeAuthApiService()
        ..verificationFailure = const ApiException(
          statusCode: 400,
          message: 'Invalid or expired OTP.',
        );
      final invalidOtp = RegistrationOtpViewModel(
        signupData: _signupData,
        authApiService: invalidOtpAuth,
        patientsApiService: FakePatientsApiService(),
      );
      addTearDown(invalidOtp.dispose);
      invalidOtp.otpController.text = '012345';
      expect(await invalidOtp.verifySignupAndContinue(), isFalse);
      expect(invalidOtp.otpError, 'Invalid or expired OTP.');
      expect(invalidOtp.shouldReturnToSignup, isFalse);

      final duplicateAuth = FakeAuthApiService()
        ..signupFailure = const ApiException(
          statusCode: 400,
          message: 'Mobile number already registered.',
        );
      final duplicate = RegistrationOtpViewModel(
        signupData: _signupData,
        authApiService: duplicateAuth,
        patientsApiService: FakePatientsApiService(),
      );
      addTearDown(duplicate.dispose);
      duplicate.otpController.text = '012345';
      expect(await duplicate.verifySignupAndContinue(), isFalse);
      expect(duplicate.shouldReturnToSignup, isTrue);
      expect(duplicate.message, 'Mobile number already registered.');
      expect(duplicateAuth.loginRequests, 0);
    },
  );

  testWidgets('signup form has no overflow at supported widths', (
    WidgetTester tester,
  ) async {
    for (final width in [320.0, 360.0, 375.0]) {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationMobilePage(authApiService: FakeAuthApiService()),
        ),
      );
      await tester.pump();

      expect(find.text('Welcome'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
