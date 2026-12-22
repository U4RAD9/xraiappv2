// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/api/services/wallet_api_service.dart';
import 'package:xraiappv2/api/models/time_slot.dart';
import 'package:xraiappv2/features/auth/widgets/welcome_animation.dart';
import 'package:xraiappv2/features/auth/widgets/welcome_brand_header.dart';
import 'package:xraiappv2/features/auth/widgets/login_brand_header.dart';
import 'package:xraiappv2/features/ai_vitals/views/pages/ai_vitals_patient_selection_page.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/models/xray_view.dart';
import 'package:xraiappv2/features/booking/repositories/patient_repository.dart';
import 'package:xraiappv2/features/booking/views/pages/quick_patient_profile_page.dart';
import 'package:xraiappv2/features/booking/views/pages/test_selection_page.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_bottom_navigation.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_header.dart';
import 'package:xraiappv2/features/dashboard/constants/dashboard_labels.dart';
import 'package:xraiappv2/features/dashboard/models/report.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_report_card.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';
import 'package:xraiappv2/features/dashboard/views/pages/patient_reports_page.dart';
import 'package:xraiappv2/features/partner/views/pages/partner_page.dart';
import 'package:xraiappv2/features/partner/views/pages/families_screen.dart';
import 'package:xraiappv2/features/partner/views/pages/package_details_screen.dart';
import 'package:xraiappv2/features/partner/views/pages/family_address_page.dart';
import 'package:xraiappv2/features/partner/views/pages/family_head_page.dart';
import 'package:xraiappv2/features/partner/views/pages/partner_placeholder_page.dart';
import 'package:xraiappv2/features/partner/widgets/partner_bottom_navigation.dart';
import 'package:xraiappv2/features/partner/widgets/family_patient_card.dart';
import 'package:xraiappv2/features/partner/widgets/health_package_option_card.dart';
import 'package:xraiappv2/features/booking/widgets/location_selection_card.dart';
import 'package:xraiappv2/features/booking/widgets/test_selection_card.dart';
import 'package:xraiappv2/features/booking/widgets/dashed_border_container.dart';
import 'package:xraiappv2/features/booking/viewmodels/test_selection_view_model.dart';
import 'package:xraiappv2/api/models/patient.dart' as api;
import 'package:xraiappv2/features/booking/widgets/booking_validation_dialog.dart';
import 'package:xraiappv2/features/booking/widgets/time_slot_selector.dart';
import 'package:xraiappv2/main.dart';
import 'helpers/fake_auth_services.dart';
import 'helpers/fake_booking_api_service.dart';
import 'helpers/fake_catalogue_api_service.dart';
import 'helpers/fake_user_api_service.dart';

List<api.Patient> _savedApiPatients = [];
late FakePatientsApiService _activePatientsApiService;

Future<void> _startDashboard(WidgetTester tester) async {
  _activePatientsApiService = FakePatientsApiService(
    initialPatients: _savedApiPatients,
  );
  await tester.pumpWidget(
    MyApp(
      patientApiService: _activePatientsApiService,
      catalogueApiService: FakeCatalogueApiService(),
      userApiService: FakeUserApiService(),
    ),
  );
  _savedApiPatients = [];
  await _navigateToDashboard(tester);
}

Future<void> _navigateToDashboard(WidgetTester tester) async {
  Navigator.of(
    tester.element(find.text('Sign up')),
  ).pushNamed<void>(AppRoutes.dashboard);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

Future<void> _pumpPatientSelectionPage(WidgetTester tester) async {
  for (var attempt = 0; attempt < 20; attempt++) {
    if (find.text('Who is this test for?').evaluate().isNotEmpty) break;
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(find.text('Who is this test for?'), findsOneWidget);
}

Future<void> _pumpFor(WidgetTester tester, Duration duration) async {
  const frameDuration = Duration(milliseconds: 16);
  while (duration > Duration.zero) {
    final step = duration > frameDuration ? frameDuration : duration;
    await tester.pump(step);
    duration -= step;
  }
}

void _seedSavedPatientFixtures() {
  _savedApiPatients = [
    const api.Patient(
      patientId: 'ankur-chauhan',
      patientName: 'Ankur Chauhan',
      age: 24,
      gender: 'MALE',
      address: 'Flat 402, Palm Grove',
      pin: '122002',
      alternateMobileNumber: '9876543210',
    ),
  ];
  SharedPreferences.setMockInitialValues({
    PatientRepository.storageKey: jsonEncode([
      {
        'id': 'ankur-chauhan',
        'name': 'Ankur Chauhan',
        'gender': 'Male',
        'age': 24,
        'mobileNumber': '9876543210',
        'homeAddress': 'Flat 402, Palm Grove',
        'pinCode': '122002',
      },
    ]),
  });
}

class _FakeWalletApiService extends WalletApiService {
  _FakeWalletApiService(this.balance);

  final double balance;

  @override
  Future<WalletBalance> getBalance() async => WalletBalance(balance);
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    _savedApiPatients = [];
  });

  test('X-Ray view selector retains its pending display state', () {
    final cases = <Set<XRayView>>[
      {XRayView.singleView},
      {XRayView.doubleView},
      {XRayView.singleView, XRayView.doubleView},
    ];

    for (final expectedViews in cases) {
      final viewModel = TestSelectionViewModel(
        patient: const Patient(id: 'patient-xray', name: 'Ankur Chauhan'),
      );
      viewModel.beginXRayViewSelection();

      for (final view in XRayView.values) {
        if (viewModel.pendingXRayViews.contains(view) !=
            expectedViews.contains(view)) {
          viewModel.toggleXRayViewSelection(view);
        }
      }

      expect(viewModel.canConfirmXRayViewSelection, isTrue);
      viewModel.confirmXRayViewSelection();
      expect(viewModel.selectedXRayViews, equals(expectedViews));
      viewModel.beginXRayViewSelection();
      expect(viewModel.pendingXRayViews, equals(expectedViews));
      viewModel.cancelXRayViewSelection();
      viewModel.dispose();
    }
  });

  test(
    'TestSelectionViewModel uses selected patient and server slots',
    () async {
      final viewModel = TestSelectionViewModel(
        patient: const Patient(
          id: 'patient-1',
          name: 'Ankur Chauhan',
          homeAddress: '12 Lake Road',
          pinCode: '560001',
        ),
        catalogueApiService: FakeCatalogueApiService(),
      );
      await viewModel.loadCatalogue();

      expect(viewModel.selectedTimeSlot, isEmpty);
      await viewModel.toggleTest('chest-x-ray');
      await viewModel.toggleTest('ecg-12-lead');
      expect(viewModel.totalPrice, 1300);
      await viewModel.toggleTest('chest-x-ray');
      expect(viewModel.totalPrice, 500);

      viewModel.beginTimeSlotSelection();
      expect(viewModel.canConfirmTimeSlotSelection, isFalse);
      viewModel.selectPendingTimeSlot(
        const TimeSlot(slotId: 'slot-2', slotName: '2 - 3 PM'),
      );
      expect(viewModel.canConfirmTimeSlotSelection, isTrue);
      viewModel.cancelTimeSlotSelection();
      expect(viewModel.selectedTimeSlot, isEmpty);
      viewModel.beginTimeSlotSelection();
      viewModel.selectPendingTimeSlot(
        const TimeSlot(slotId: 'slot-1', slotName: '9 - 10 AM'),
      );
      viewModel.confirmTimeSlotSelection();
      expect(viewModel.selectedTimeSlot, '9 - 10 AM');
      viewModel.setPrescription(
        const PrescriptionAttachment(
          name: 'referral.pdf',
          path: '/referral.pdf',
        ),
      );
      viewModel.setPrescription(
        const PrescriptionAttachment(name: 'updated-referral.pdf'),
      );
      viewModel.selectPaymentMode(PaymentMode.paytm);
      expect(viewModel.canContinue, isTrue);

      final booking = viewModel.createBookingDetails();
      expect(booking.patient.name, 'Ankur Chauhan');
      expect(booking.tests.map((test) => test.id), ['ecg-12-lead']);
      expect(booking.totalPrice, 500);
      expect(booking.location, VisitLocation.homeVisit);
      expect(booking.locationId, 'location-1');
      expect(booking.slotId, 'slot-1');
      final today = DateTime.now();
      expect(booking.date, DateTime(today.year, today.month, today.day));
      expect(booking.address?.lineOne, '12 Lake Road');
      expect(booking.timeSlot, '9 - 10 AM');
      expect(booking.paymentMode, PaymentMode.paytm);
      expect(booking.prescription?.name, 'updated-referral.pdf');

      viewModel.removePrescription();
      expect(viewModel.prescription, isNull);
      viewModel.dispose();
    },
  );

  test('TestSelectionViewModel validates required booking fields', () async {
    final catalogueApiService = FakeCatalogueApiService();
    final viewModel = TestSelectionViewModel(
      patient: const Patient(id: 'patient-validation', name: 'Ankur Chauhan'),
      catalogueApiService: catalogueApiService,
    );
    await viewModel.loadCatalogue();
    await viewModel.selectLocation(catalogueApiService.locations.first);
    const address = BookingAddress(
      id: 'validation-address',
      label: 'Home',
      lineOne: '10 Main Street',
      lineTwo: 'Gurgaon',
    );
    viewModel.addAddress(address);

    try {
      expect(
        viewModel.validateContinue(),
        'Please select at least one test to continue.',
      );
      await viewModel.toggleTest('blood-test');
      expect(
        viewModel.validateContinue(),
        'Please select a payment method to continue.',
      );
      expect(
        viewModel.validatePayNow(),
        'Please select a payment method to continue.',
      );

      viewModel.toggleAddressSelection();
      expect(
        viewModel.validateContinue(),
        'Please select or add a home address to continue.',
      );
      expect(
        viewModel.validateCashOnDelivery(),
        'Please select or add a home address to continue.',
      );
      expect(viewModel.paymentMode, PaymentMode.cashOnDelivery);

      viewModel.toggleAddressSelection();
      viewModel.beginTimeSlotSelection();
      viewModel.selectPendingTimeSlot(
        const TimeSlot(slotId: 'slot-1', slotName: '9 - 10 AM'),
      );
      viewModel.confirmTimeSlotSelection();
      expect(viewModel.validateCashOnDelivery(), isNull);
      expect(viewModel.validateContinue(), isNull);
      expect(viewModel.validatePayNow(), isNull);
    } finally {
      viewModel.deleteAddress(address.id);
      viewModel.dispose();
    }
  });

  test('TestSelectionViewModel gets prices for selected services', () async {
    final viewModel = TestSelectionViewModel(
      patient: const Patient(
        id: 'patient-multiple',
        name: 'Ankur Chauhan',
        homeAddress: '12 Lake Road',
        pinCode: '560001',
      ),
      catalogueApiService: FakeCatalogueApiService(),
    );
    await viewModel.loadCatalogue();

    await viewModel.toggleTest(TestSelectionViewModel.chestXRayTestId);
    await viewModel.toggleTest(TestSelectionViewModel.ecgTestId);
    await viewModel.toggleTest('blood-test');
    expect(viewModel.selectedTests.map((test) => test.id), [
      'chest-x-ray',
      'ecg-12-lead',
      'blood-test',
    ]);
    expect(viewModel.totalPrice, 1700);

    await viewModel.toggleTest('blood-test');
    expect(viewModel.selectedTests.map((test) => test.id), [
      'chest-x-ray',
      'ecg-12-lead',
    ]);
    expect(viewModel.totalPrice, 1300);

    viewModel.beginXRayViewSelection();
    viewModel.toggleXRayViewSelection(XRayView.singleView);
    viewModel.confirmXRayViewSelection();
    expect(viewModel.totalPrice, 1300);

    viewModel.beginTimeSlotSelection();
    viewModel.selectPendingTimeSlot(
      const TimeSlot(slotId: 'slot-1', slotName: '9 - 10 AM'),
    );
    viewModel.confirmTimeSlotSelection();
    viewModel.selectPaymentMode(PaymentMode.paytm);
    final booking = viewModel.createBookingDetails();
    expect(booking.tests.map((test) => test.id), [
      'chest-x-ray',
      'ecg-12-lead',
    ]);
    expect(booking.totalPrice, 1300);
    await viewModel.toggleTest(TestSelectionViewModel.ecgTestId);
    expect(viewModel.totalPrice, 800);
    expect(viewModel.selectedTests.map((test) => test.id), ['chest-x-ray']);
    viewModel.dispose();
  });

  testWidgets('Test selection card can show a fetched price', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TestSelectionCard(
            test: const DiagnosticTest(
              id: 'chest-x-ray',
              name: 'Chest X-Ray',
              price: 800,
            ),
            isSelected: false,
            onTap: () {},
            priceText: '₹800',
          ),
        ),
      ),
    );

    expect(find.text('Chest X-Ray'), findsOneWidget);
    expect(find.text('₹800'), findsOneWidget);
  });

  testWidgets('Welcome screen shows XRAi branding and actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        patientApiService: FakePatientsApiService(),
        catalogueApiService: FakeCatalogueApiService(),
        userApiService: FakeUserApiService(),
      ),
    );
    await tester.pump();
    await tester.runAsync(() async {
      final context = tester.element(find.byType(WelcomeAnimation));
      await Future.wait([
        precacheImage(
          const AssetImage('assets/images/city_background.jpg'),
          context,
        ),
        precacheImage(
          const AssetImage('assets/images/greenery_background.jpg'),
          context,
        ),
        precacheImage(const AssetImage('assets/images/Scooter.png'), context),
      ]);
    });
    await tester.pump();

    expect(find.text('XRAi DIGITAL'), findsOneWidget);
    expect(find.byType(WelcomeBrandHeader), findsOneWidget);
    expect(find.byType(WelcomeAnimation), findsOneWidget);
    final backgroundImages = tester.widgetList<Image>(
      find.descendant(
        of: find.byType(WelcomeAnimation),
        matching: find.byType(Image),
      ),
    );
    final assetNames = backgroundImages
        .map((image) => (image.image as AssetImage).assetName)
        .toSet();
    expect(
      assetNames,
      containsAll([
        'assets/images/city_background.jpg',
        'assets/images/greenery_background.jpg',
        'assets/images/Scooter.png',
      ]),
    );
    expect(find.byKey(const ValueKey('welcome-scooter')), findsOneWidget);
    expect(find.byKey(const ValueKey('welcome-scene')), findsOneWidget);
    expect(find.byKey(const ValueKey('welcome-road')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(WelcomeAnimation),
        matching: find.byType(ClipRRect),
      ),
      findsNothing,
    );
    expect(find.text('Sign up'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    final signUpButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Sign up'),
    );
    expect(signUpButton.onPressed, isNotNull);
    expect(signUpButton.style!.backgroundColor!.resolve({}), AppColors.white);
    expect(
      signUpButton.style!.backgroundColor!.resolve({WidgetState.pressed}),
      AppColors.background,
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const Color(0xFF1C4139),
    );
  });

  testWidgets('valid saved sessions open the dashboard', (tester) async {
    final tokenStorage = FakeAuthTokenStore()..token = 'saved-token';
    await tester.pumpWidget(
      MyApp(
        authApiService: FakeAuthApiService(),
        tokenStorage: tokenStorage,
        userApiService: FakeUserApiService(),
      ),
    );
    await _pumpFor(tester, const Duration(milliseconds: 400));

    expect(tokenStorage.clearRequests, 0);
  });

  testWidgets('invalid saved sessions are cleared and stay on welcome', (
    tester,
  ) async {
    final tokenStorage = FakeAuthTokenStore()..token = 'expired-token';
    await tester.pumpWidget(
      MyApp(
        authApiService: FakeAuthApiService(sessionValid: false),
        tokenStorage: tokenStorage,
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('XRAi DIGITAL'), findsOneWidget);
    expect(tokenStorage.token, isNull);
    expect(tokenStorage.clearRequests, 1);
  });

  testWidgets('Welcome screen fits a compact viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(
        patientApiService: FakePatientsApiService(),
        catalogueApiService: FakeCatalogueApiService(),
        userApiService: FakeUserApiService(),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Sign up'), findsOneWidget);
  });

  testWidgets('Booking route without a patient returns to patient selection', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MyApp(
        patientApiService: FakePatientsApiService(),
        catalogueApiService: FakeCatalogueApiService(),
        userApiService: FakeUserApiService(),
      ),
    );

    Navigator.of(
      tester.element(find.text('Sign up')),
    ).pushNamed<void>(AppRoutes.selectTests);
    await _pumpPatientSelectionPage(tester);

    expect(find.text('Who is this test for?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sign up collects details before OTP and completes signup', (
    WidgetTester tester,
  ) async {
    final authApiService = FakeAuthApiService();
    final patientsApiService = FakePatientsApiService();
    tester.view.physicalSize = const Size(320, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(
        authApiService: authApiService,
        patientApiService: patientsApiService,
        bookingApiService: FakeBookingApiService(),
        catalogueApiService: FakeCatalogueApiService(),
        userApiService: FakeUserApiService(),
        tokenStorage: FakeAuthTokenStore(),
      ),
    );
    await tester.tap(find.text('Sign up'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byKey(const ValueKey('signup-title')), findsOneWidget);
    expect(
      find.text(
        'Please fill out details to signup and start booking your slot',
      ),
      findsOneWidget,
    );
    final sendOtp = find.descendant(
      of: find.byKey(const ValueKey('signup-send-otp')),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(sendOtp).onTap, isNull);

    Future<void> enterSignupField(String key, String value) async {
      final field = find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }

    await enterSignupField('signup-phone', '9876543210');
    await enterSignupField('signup-password', 'Welcome123');
    await enterSignupField('signup-full-name', 'Anita Rao');
    await enterSignupField('signup-email', '');
    await tester.ensureVisible(find.byKey(const ValueKey('signup-gender')));
    await tester.tap(find.byKey(const ValueKey('signup-gender')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Male').last);
    await tester.pump();
    await enterSignupField('signup-age', '32');
    expect(tester.widget<InkWell>(sendOtp).onTap, isNull);
    final consent = find.byKey(const ValueKey('signup-consent-checkbox'));
    await tester.ensureVisible(consent);
    await tester.tap(consent);
    await tester.pump();
    expect(tester.widget<InkWell>(sendOtp).onTap, isNotNull);
    await tester.ensureVisible(sendOtp);
    await tester.tap(sendOtp);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Verify mobile number'), findsOneWidget);
    final otpInput = find.descendant(
      of: find.byKey(const ValueKey('registration-otp-input')),
      matching: find.byType(TextField),
    );
    final verifyTap = find.ancestor(
      of: find.text('Verify OTP'),
      matching: find.byType(InkWell),
    );
    await tester.enterText(otpInput, '012345');
    await tester.pump();
    expect(tester.widget<InkWell>(verifyTap).onTap, isNotNull);
    expect(tester.widget<TextField>(otpInput).controller?.text, '012345');
    await tester.tap(verifyTap);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(authApiService.lastOtp, '012345');
    expect(authApiService.signupRequests, 1);
    expect(authApiService.loginRequests, 1);
    expect(authApiService.registrationOtpRequests, 1);
    final signupRequest = authApiService.lastSignupRequest!;
    expect(signupRequest, {
      'MobileNumber': '9876543210',
      'MPIN': 'Welcome123',
      'FullName': 'Anita Rao',
      'Email': '',
      'Gender': 'Male',
      'Age': 32,
      'verification_token': 'verification-token',
      'consentRecord': signupRequest['consentRecord'],
    });
    expect(signupRequest.containsKey('otp'), isFalse);
    final consentRecord =
        signupRequest['consentRecord']! as Map<String, Object?>;
    expect(consentRecord['noticeVersion'], 'DPDP-1.0');
    expect(consentRecord['required'], {
      'a': true,
      'b': true,
      'c': true,
      'd': true,
      'e': true,
    });
    expect(consentRecord['optional'], {'f': false, 'g': false, 'h': false});
    expect(
      DateTime.tryParse(consentRecord['timestamp']! as String)?.isUtc,
      isTrue,
    );
    expect(patientsApiService.addPatientRequests, 1);
    expect(patientsApiService.listPatientsRequests, 1);
    expect(patientsApiService.lastPatient, {
      'patient_name': 'Anita Rao',
      'age': 32,
      'gender': 'Male',
      'address': '',
      'pin': '',
      'email': null,
      'alternate_mobile_number': '9876543210',
    });
    expect(find.text('Check Your Vitals'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard opens and dashboard tabs change', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _startDashboard(tester);

    final digitalHealth = tester.widget<Text>(find.text('DIGITAL'));
    expect(digitalHealth.style!.color, Colors.black);
    expect(find.text('Diagnostics At Your Doorsteps'), findsOneWidget);
    expect(find.text('Book a Test'), findsWidgets);
    expect(find.text('Health Package'), findsOneWidget);
    final bookTestButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Book a Test').first,
    );
    expect(
      bookTestButton.style!.backgroundColor!.resolve({}),
      const Color(0xFF0DB39E),
    );
    expect(bookTestButton.style!.foregroundColor!.resolve({}), Colors.white);
    expect(find.text('Check Your Vitals'), findsOneWidget);
    final bookTestFinder = find
        .widgetWithText(OutlinedButton, 'Book a Test')
        .first;
    final healthPackageFinder = find.widgetWithText(
      OutlinedButton,
      'Health Package',
    );
    final bookTestSize = tester.getSize(bookTestFinder);
    final healthPackageSize = tester.getSize(healthPackageFinder);
    expect(bookTestSize.width, healthPackageSize.width);
    expect(bookTestSize.height, healthPackageSize.height);
    expect(bookTestSize.width, lessThan(140));
    expect(
      tester.getTopLeft(bookTestFinder).dx,
      tester.getTopLeft(healthPackageFinder).dx,
    );
    final promoBackground = tester.widget<Image>(
      find.byKey(const ValueKey('dashboard-promo-background')),
    );
    expect(
      (promoBackground.image as AssetImage).assetName,
      'assets/images/Sunny City Scooter Delivery.png',
    );
    expect(promoBackground.fit, BoxFit.cover);
    final healthPackageButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Health Package'),
    );
    expect(
      healthPackageButton.style!.backgroundColor!.resolve({}),
      const Color(0xFF0DB39E),
    );
    expect(
      healthPackageButton.style!.foregroundColor!.resolve({}),
      Colors.white,
    );
    expect(
      healthPackageButton.style!.side!.resolve({})?.style,
      BorderStyle.none,
    );
    final viewReportButtons = tester.widgetList<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'View Report'),
    );
    final bookAgainButtons = tester.widgetList<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Book Again'),
    );
    expect(viewReportButtons, isEmpty);
    expect(bookAgainButtons, isEmpty);
    for (final button in viewReportButtons) {
      expect(
        button.style!.backgroundColor!.resolve({}),
        AppColors.dashboardReportActionBackground,
      );
      expect(
        button.style!.foregroundColor!.resolve({}),
        AppColors.dashboardAction,
      );
      expect(button.style!.side!.resolve({})?.style, BorderStyle.none);
      expect(tester.getSize(find.byWidget(button)).height, 38);
    }
    for (final button in bookAgainButtons) {
      expect(
        button.style!.backgroundColor!.resolve({}),
        AppColors.dashboardAction,
      );
      expect(button.style!.foregroundColor!.resolve({}), AppColors.white);
      expect(button.style!.side!.resolve({})?.style, BorderStyle.none);
      expect(tester.getSize(find.byWidget(button)).height, 38);
    }
    expect(tester.takeException(), isNull);
    expect(
      find.ancestor(
        of: find.widgetWithText(OutlinedButton, 'Health Package'),
        matching: find.byType(CustomPaint),
      ),
      findsWidgets,
    );
    final bannerStack = tester.widget<Stack>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('dashboard-promo-background')),
            matching: find.byType(Stack),
          )
          .first,
    );
    expect(bannerStack.children, hasLength(2));
    expect(find.text('UPCOMING APPOINTMENT'), findsOneWidget);
    expect(find.text('No upcoming appointment'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(DashboardHeader),
        matching: find.byKey(const ValueKey('xrai-logo')),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<DashboardBottomNavigation>(
            find.byType(DashboardBottomNavigation),
          )
          .selectedIndex,
      0,
    );
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byType(DashboardBottomNavigation),
              matching: find.byIcon(Icons.home_rounded),
            ),
          )
          .color,
      AppColors.dashboardAccent,
    );
    expect(tester.takeException(), isNull);

    final reportsDestination = find.descendant(
      of: find.byType(DashboardBottomNavigation),
      matching: find.text('Reports'),
    );
    await tester.tap(reportsDestination);
    await tester.pump();

    expect(find.byType(PatientReportsPage), findsOneWidget);
    expect(find.text('My Reports'), findsOneWidget);
    expect(
      tester
          .widget<DashboardBottomNavigation>(
            find.byType(DashboardBottomNavigation),
          )
          .selectedIndex,
      2,
    );
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byType(DashboardBottomNavigation),
              matching: find.byIcon(Icons.description_rounded),
            ),
          )
          .color,
      AppColors.dashboardAccent,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Health Package CTA pushes the health packages screen', (
    WidgetTester tester,
  ) async {
    await _startDashboard(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Health Package'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Health Packages'), findsOneWidget);
    expect(find.text('No health packages available right now'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Diagnostics At Your Doorsteps'), findsOneWidget);
  });

  testWidgets('Bottom navigation fits five items and Call XRAi keeps the tab', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var callCount = 0;
    var selectedIndex = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: DashboardBottomNavigation(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) => selectedIndex = index,
            onCallXrai: () => callCount++,
          ),
        ),
      ),
    );

    for (final label in [
      'Home',
      'Bookings',
      'Reports',
      'Profile',
      'Call XRAi',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('dashboard-call-xrai-tab')));
    await tester.pump();
    expect(callCount, 1);
    expect(selectedIndex, 0);
  });

  testWidgets('Dashboard wallet bar shows zero balance and Recharge', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardHeader(
            onAiVitalView: () {},
            greetingName: 'Ankur Sharma',
          ),
        ),
      ),
    );

    await tester.pump();

    expect(find.text(dashboardWalletLabel), findsOneWidget);
    expect(find.text('₹0.00'), findsOneWidget);
    expect(find.text(walletRechargeLabel), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dashboard-wallet-recharge')));
    await tester.pump();
    expect(find.text('Recharge is coming soon'), findsOneWidget);
  });

  testWidgets('Dashboard wallet formats Indian balance', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardHeader(
            onAiVitalView: () {},
            greetingName: 'Ankur Sharma',
            walletApiService: _FakeWalletApiService(1250.5),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('₹1,250.50'), findsOneWidget);
  });

  testWidgets('Dashboard wallet bar fits at 360px without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: DashboardHeader(
              onAiVitalView: () {},
              greetingName: 'Ankur Sharma',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final walletBar = find.byKey(const ValueKey('dashboard-wallet-bar'));
    final vitalsButton = find.byKey(const ValueKey('dashboard-ai-vital-view'));
    final greeting = find.byKey(const ValueKey('dashboard-greeting'));
    expect(walletBar, findsOneWidget);
    expect(find.text('Manage your home tests and reports.'), findsOneWidget);
    expect(tester.getTopLeft(walletBar).dy, tester.getTopLeft(vitalsButton).dy);
    expect(
      tester.getSize(walletBar).height,
      tester.getSize(vitalsButton).height,
    );
    expect(tester.getTopRight(walletBar).dx, tester.getTopRight(greeting).dx);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard Check Your Vitals CTA opens patient selection', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _startDashboard(tester);

    final greeting = find.byKey(const ValueKey('dashboard-greeting'));
    final aiVitalView = find.byKey(const ValueKey('dashboard-ai-vital-view'));
    expect(greeting, findsOneWidget);
    expect(
      find.ancestor(of: greeting, matching: find.byType(DashboardHeader)),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('dashboard-profile-button')),
      findsNothing,
    );
    expect(find.text('Check Your Vitals'), findsOneWidget);
    expect(
      tester.getTopLeft(greeting).dy,
      lessThan(tester.getTopLeft(aiVitalView).dy),
    );
    expect(tester.getSize(aiVitalView).width, lessThan(120));
    expect(find.byKey(const ValueKey('dashboard-wallet-bar')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(aiVitalView);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(AiVitalsPatientSelectionPage), findsOneWidget);
    expect(find.text('AI Vitals'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AI Vitals patient addition keeps its existing local flow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final patientsApiService = FakePatientsApiService();

    await tester.pumpWidget(
      MyApp(
        patientApiService: patientsApiService,
        catalogueApiService: FakeCatalogueApiService(),
        userApiService: FakeUserApiService(),
      ),
    );
    Navigator.of(
      tester.element(find.text('Sign up')),
    ).pushNamed<void>(AppRoutes.aiVitalsPatientSelection);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ai-vitals-add-patient')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('profile-full-name')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-age')), findsOneWidget);
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('Others'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-mobile-number')), findsNothing);
    expect(find.byKey(const ValueKey('profile-address')), findsNothing);
    expect(find.byKey(const ValueKey('profile-pin-code')), findsNothing);
    expect(find.byKey(const ValueKey('profile-email-address')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('profile-full-name')),
      'AI Vitals Patient',
    );
    await tester.tap(find.text('Male'));

    final continueButton = find.byKey(
      const ValueKey('patient-profile-continue'),
    );
    await tester.enterText(find.byKey(const ValueKey('profile-age')), '0');
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pump();
    expect(find.text('Enter an age from 1 to 120 years.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('profile-age')), '121');
    await tester.tap(continueButton);
    await tester.pump();
    expect(find.text('Enter an age from 1 to 120 years.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('profile-age')), '35');
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.byType(QuickPatientProfilePage), findsNothing);
    expect(patientsApiService.addPatientRequests, 0);
    final savedPatients = await PatientRepository().loadPatients();
    final savedPatient = savedPatients.single;
    expect(savedPatient.name, 'AI Vitals Patient');
    expect(savedPatient.age, 35);
    expect(savedPatient.gender, 'Male');
    expect(savedPatient.mobileNumber, isEmpty);
    expect(savedPatient.homeAddress, isEmpty);
    expect(savedPatient.pinCode, isEmpty);
    expect(savedPatient.emailAddress, isNull);
    expect(find.byType(AiVitalsPatientSelectionPage), findsOneWidget);
    expect(find.text('AI Vitals Patient'), findsOneWidget);
    expect(find.text('null'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recent report cards fit on a 375px screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DashboardReportCard(
                  report: const Report(
                    testName: 'HbA1c & Fasting Glucose',
                    date: '04 Sep 2024',
                    verifiedBy: 'Dr. Mehra',
                    status: 'Reviewed',
                  ),
                  onViewReport: () {},
                  onBookAgain: () {},
                ),
                const SizedBox(height: 12),
                DashboardReportCard(
                  report: const Report(
                    testName: 'Thyroid Profile (TSH, T3, T4)',
                    date: '12 Sep 2024',
                    verifiedBy: 'Dr. Mehra',
                    status: 'Normal',
                  ),
                  onViewReport: () {},
                  onBookAgain: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Dashboard profile drawer opens and closes without leaving home',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _startDashboard(tester);
      await tester.tap(find.byKey(const ValueKey('dashboard-profile-tab')));
      await _pumpFor(tester, const Duration(milliseconds: 350));

      expect(
        find.byKey(const ValueKey('dashboard-profile-screen')),
        findsOneWidget,
      );
      expect(find.text('Ankur Sharma'), findsOneWidget);
      expect(find.text('ankur@example.com'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      expect(find.text('Verified'), findsNothing);
      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.text('Help & Support'), findsOneWidget);

      await tester.ensureVisible(find.text('Help & Support'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Home'));
      await _pumpFor(tester, const Duration(milliseconds: 350));
      expect(find.text('Hello, Ankur 👋'), findsOneWidget);
    },
  );

  testWidgets('Profile drawer menu and logout confirmation work', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _startDashboard(tester);
    await tester.tap(find.byKey(const ValueKey('dashboard-profile-tab')));
    await _pumpFor(tester, const Duration(milliseconds: 350));
    await tester.tap(find.text('Settings'));
    await _pumpFor(tester, const Duration(milliseconds: 350));

    expect(
      find.text('Dashboard settings will be available here.'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MyApp(
        patientApiService: FakePatientsApiService(),
        catalogueApiService: FakeCatalogueApiService(),
        userApiService: FakeUserApiService(),
      ),
    );
    await tester.pump();
    await _navigateToDashboard(tester);
    await tester.tap(find.byKey(const ValueKey('dashboard-profile-tab')));
    await _pumpFor(tester, const Duration(milliseconds: 350));
    await tester.tap(find.byKey(const ValueKey('dashboard-logout')));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.byKey(const ValueKey('dashboard-profile-screen')),
      findsOneWidget,
    );
  });

  testWidgets('Bookings opens the booking list and partner destinations work', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _startDashboard(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(DashboardBottomNavigation),
        matching: find.text('Bookings'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Bookings'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: const PartnerPage()));
    await tester.pumpAndSettle();
    expect(find.byType(PartnerPage), findsOneWidget);
    expect(find.text('XRAi Digital'), findsOneWidget);
    expect(find.text('PARTNER'), findsOneWidget);
    expect(find.text('QUICK ACTIONS'), findsOneWidget);
    expect(find.text('PROFILE LIST'), findsOneWidget);
    expect(find.text('235'), findsOneWidget);
    expect(find.text('CL-4B754F'), findsOneWidget);
    expect(find.text('demo@u4rad.com'), findsOneWidget);
    expect(find.text('7688909125'), findsOneWidget);
    expect(find.text('ChannelPartner'), findsOneWidget);
    expect(find.byType(DashboardBottomNavigation), findsNothing);
    expect(
      tester
          .widget<PartnerBottomNavigation>(find.byType(PartnerBottomNavigation))
          .selectedIndex,
      0,
    );

    Future<void> checkQuickAction(String actionKey, String title) async {
      await tester.ensureVisible(find.byKey(ValueKey(actionKey)));
      await tester.tap(find.byKey(ValueKey(actionKey)));
      await tester.pumpAndSettle();
      expect(find.byType(PartnerPlaceholderPage), findsOneWidget);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
      );
      Navigator.of(tester.element(find.byType(PartnerPlaceholderPage))).pop();
      await tester.pumpAndSettle();
    }

    await checkQuickAction('partner-action-reports', 'Reports');
    await checkQuickAction('partner-action-camp-schedule', 'Camp Schedule');
    await checkQuickAction('partner-action-clients', 'Clients');

    await tester.ensureVisible(find.byKey(const ValueKey('partner-register')));
    await tester.tap(find.byKey(const ValueKey('partner-register')));
    await tester.pumpAndSettle();
    expect(find.byType(PartnerPlaceholderPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Partner Registration'),
      ),
      findsOneWidget,
    );
    Navigator.of(tester.element(find.byType(PartnerPlaceholderPage))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('partner-tab-Package')));
    await tester.pump();
    expect(find.byType(PackageDetailsScreen), findsOneWidget);
    expect(find.text('PACKAGE DETAILS'), findsOneWidget);
    expect(find.text('SELECT HEALTH PACKAGE'), findsOneWidget);
    expect(find.text('₹2,500 / family'), findsOneWidget);
    expect(find.text('2 Tests'), findsOneWidget);
    expect(find.text('Fasting Blood Glucose'), findsOneWidget);
    expect(
      tester
          .widget<HealthPackageOptionCard>(
            find.byKey(const ValueKey('package-option-demo-package')),
          )
          .isSelected,
      isTrue,
    );
    expect(
      tester
          .widget<PartnerBottomNavigation>(find.byType(PartnerBottomNavigation))
          .selectedIndex,
      1,
    );
    await tester.tap(
      find.byKey(const ValueKey('package-option-senior-cardiac')),
    );
    await tester.pump();
    expect(
      tester
          .widget<HealthPackageOptionCard>(
            find.byKey(const ValueKey('package-option-senior-cardiac')),
          )
          .isSelected,
      isTrue,
    );
    expect(find.text('₹3,200 / family'), findsOneWidget);
    expect(find.text('2 Tests'), findsNothing);
    expect(find.text('Fasting Blood Glucose'), findsNothing);
    expect(
      find.text('Service details are not configured for this package.'),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('select-health-package')),
    );
    await tester.tap(find.byKey(const ValueKey('select-health-package')));
    await tester.pumpAndSettle();
    expect(find.byType(FamilyAddressPage), findsOneWidget);
    expect(find.text('Family Address'), findsOneWidget);
    expect(
      find.text('Enter the family contact and location details.'),
      findsOneWidget,
    );
    final addressViewModel = tester
        .widget<FamilyAddressPage>(find.byType(FamilyAddressPage))
        .viewModel;
    expect(addressViewModel.savedAddress, isNull);
    await tester.tap(find.byKey(const ValueKey('family-address-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid 10-digit mobile number.'), findsOneWidget);
    expect(find.text('Enter a valid 6-digit pincode.'), findsOneWidget);
    expect(find.text('Enter a village.'), findsOneWidget);
    expect(find.text('Enter a district.'), findsOneWidget);
    expect(find.text('Enter a state.'), findsOneWidget);

    Future<void> enterAddressField(String name, String value) async {
      final field = find.byKey(ValueKey('family-address-$name'));
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }

    await enterAddressField('mobileNumber', '12345');
    await enterAddressField('addressLine1', '12 Market Road');
    await enterAddressField('addressLine2', 'Near bus stand');
    await enterAddressField('pincode', '12345');
    await enterAddressField('village', 'Bengaluru');
    await enterAddressField('gramPanchayat', 'Central Panchayat');
    await enterAddressField('district', 'Bengaluru Urban');
    await enterAddressField('block', 'East Block');
    await enterAddressField('state', 'Karnataka');
    await tester.ensureVisible(
      find.byKey(const ValueKey('family-address-confirm')),
    );
    await tester.tap(find.byKey(const ValueKey('family-address-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid 10-digit mobile number.'), findsOneWidget);
    expect(find.text('Enter a valid 6-digit pincode.'), findsOneWidget);

    await enterAddressField('mobileNumber', '9876543210');
    await enterAddressField('pincode', '560001');
    await tester.ensureVisible(
      find.byKey(const ValueKey('family-address-confirm')),
    );
    await tester.tap(find.byKey(const ValueKey('family-address-confirm')));
    await tester.pumpAndSettle();
    expect(find.byType(FamilyHeadPage), findsOneWidget);
    final familyHeadPage = tester.widget<FamilyHeadPage>(
      find.byType(FamilyHeadPage),
    );
    expect(familyHeadPage.selectedPackage.name, 'Senior Cardiac');
    expect(familyHeadPage.selectedPackage.price, 3200);
    expect(familyHeadPage.address.mobileNumber, '9876543210');
    expect(familyHeadPage.address.pincode, '560001');
    expect(familyHeadPage.address.village, 'Bengaluru');
    expect(addressViewModel.savedAddress?.mobileNumber, '9876543210');
    expect(addressViewModel.savedAddress?.addressLine1, '12 Market Road');
    await tester.tap(find.byKey(const ValueKey('family-head-back')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('family-address-mobileNumber')),
          )
          .initialValue,
      '9876543210',
    );
    await tester.tap(find.byKey(const ValueKey('family-address-back')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('select-health-package')),
    );
    await tester.tap(find.byKey(const ValueKey('select-health-package')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('family-address-mobileNumber')),
          )
          .initialValue,
      '9876543210',
    );
    await tester.tap(find.byKey(const ValueKey('family-address-back')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<PackageDetailsScreen>(find.byType(PackageDetailsScreen))
          .viewModel
          .confirmedPackage
          ?.name,
      'Senior Cardiac',
    );

    await tester.tap(find.byKey(const ValueKey('partner-tab-Families')));
    await tester.pump();
    expect(find.byType(FamiliesScreen), findsOneWidget);
    expect(find.text('PATIENT LIST'), findsOneWidget);
    expect(find.text('PARTNER MASTER WALLET'), findsOneWidget);
    expect(find.text('₹11,000'), findsOneWidget);
    expect(find.text('28.5k'), findsOneWidget);
    expect(find.text('17.5k'), findsOneWidget);
    expect(find.byType(FamilyPatientCard), findsNWidgets(2));
    expect(
      tester
          .widget<PartnerBottomNavigation>(find.byType(PartnerBottomNavigation))
          .selectedIndex,
      2,
    );
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byType(PartnerBottomNavigation),
              matching: find.byIcon(Icons.groups_rounded),
            ),
          )
          .color,
      AppColors.teal,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('partner-wallet-top-up')),
    );
    await tester.tap(find.byKey(const ValueKey('partner-wallet-top-up')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Wallet Top-up'),
      ),
      findsOneWidget,
    );
    Navigator.of(tester.element(find.byType(PartnerPlaceholderPage))).pop();
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('family-id-search')),
      'fam-2026-000101',
    );
    await tester.pump();
    expect(find.byType(FamilyPatientCard), findsNWidgets(2));
    await tester.enterText(
      find.byKey(const ValueKey('family-id-search')),
      'does-not-exist',
    );
    await tester.pump();
    expect(find.byType(FamilyPatientCard), findsNothing);
    expect(find.text('No families match that Family ID.'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('family-id-search')), '');
    await tester.pump();

    Future<void> checkPatientAction(String key, String title) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
      );
      Navigator.of(tester.element(find.byType(PartnerPlaceholderPage))).pop();
      await tester.pumpAndSettle();
    }

    await checkPatientAction('family-view-details-0', 'Family Details');
    await checkPatientAction('family-ai-vital-0', 'AI Vital');
    await checkPatientAction('family-view-roster-0', 'Patient Roster');

    await tester.tap(find.byKey(const ValueKey('partner-tab-Dashboard')));
    await tester.pump();
    expect(find.text('QUICK ACTIONS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Partner bottom navigation stays fixed on a compact screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await tester.pumpWidget(MaterialApp(home: const PartnerPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('partner-tab-Package')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('select-health-package')),
    );
    await tester.tap(find.byKey(const ValueKey('select-health-package')));
    await tester.pumpAndSettle();
    expect(find.byType(FamilyAddressPage), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    final mobileField = find.byKey(
      const ValueKey('family-address-mobileNumber'),
    );
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: mobileField, matching: find.byType(TextField)),
          )
          .keyboardType,
      TextInputType.phone,
    );
    await tester.ensureVisible(mobileField);
    await tester.enterText(mobileField, '9876543210');
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('family-address-confirm')),
    );
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const ValueKey('family-address-pincode')),
              matching: find.byType(TextField),
            ),
          )
          .keyboardType,
      TextInputType.number,
    );
    expect(find.byType(FamilyAddressPage), findsOneWidget);
    expect(
      find.byKey(const ValueKey('family-address-confirm')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard remains usable on a compact viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _startDashboard(tester);

    expect(find.byType(DashboardBottomNavigation), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard report and appointment actions work', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _startDashboard(tester);

    expect(find.text('NABL Accredited Diagnostics'), findsNothing);
    expect(find.text('No reports yet'), findsOneWidget);
    expect(find.byType(DashboardBottomNavigation), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Original test selection layout uses catalogue groups', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final catalogueApiService = FakeCatalogueApiService();
    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'patient-original-design',
            name: 'Ankur Chauhan',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: catalogueApiService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('What test do you need?'), findsOneWidget);
    expect(find.text('Tap any test to add or remove it'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
    final diagnosticsCard = find.byKey(const ValueKey('test-card-group-1'));
    expect(diagnosticsCard, findsOneWidget);
    expect(
      find.ancestor(
        of: diagnosticsCard,
        matching: find.byType(DashedBorderContainer),
      ),
      findsOneWidget,
    );
    expect(find.text('\u20B9800'), findsNothing);

    await tester.tap(diagnosticsCard);
    await tester.pumpAndSettle();
    expect(find.text('SELECT OPTION'), findsOneWidget);
    expect(find.text('Chest X-Ray'), findsOneWidget);
    expect(find.text('ECG (12 Lead)'), findsOneWidget);
    expect(find.text('Blood Test'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('booking-option-chest-x-ray')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('booking-option-confirm')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TestSelectionCard>(diagnosticsCard).isSelected,
      isTrue,
    );
    expect(find.text('\u20B9800'), findsWidgets);
    await tester.tap(diagnosticsCard);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('booking-option-remove')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TestSelectionCard>(diagnosticsCard).isSelected,
      isFalse,
    );

    final homeVisit = find.byKey(const ValueKey('location-home-visit'));
    final labVisit = find.byKey(const ValueKey('location-lab-visit'));
    expect(tester.widget<LocationSelectionCard>(homeVisit).isSelected, isTrue);
    expect(labVisit, findsNothing);
    expect(find.text('HOME ADDRESS'), findsOneWidget);

    final timeSlotDropdown = find.byKey(const ValueKey('time-slot-dropdown'));
    await tester.ensureVisible(timeSlotDropdown);
    await tester.tap(timeSlotDropdown);
    await tester.pumpAndSettle();
    expect(find.text('SELECT TIME SLOT'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('booking-select-date')), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('booking-time-slot-option-slot-2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('booking-time-slot-confirm')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TimeSlotSelector>(find.byType(TimeSlotSelector))
          .selectedTimeSlot,
      '2 - 3 PM',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('New patients are saved by the API and selected for booking', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});

    await _startDashboard(tester);
    await tester.ensureVisible(find.text('Book a Test').first);
    await tester.tap(find.text('Book a Test').first);
    await _pumpPatientSelectionPage(tester);
    expect(find.byKey(const ValueKey('no-saved-patients')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('add-new-patient')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-mobile-number')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-address')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-pin-code')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-email-address')), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('patient-profile-continue')),
    );
    await tester.tap(find.byKey(const ValueKey('patient-profile-continue')));
    await tester.pump();
    expect(find.text('Please enter the patient\'s full name.'), findsOneWidget);
    expect(find.text('Please select a gender.'), findsOneWidget);
    expect(find.text('Enter exactly 10 digits.'), findsOneWidget);
    expect(find.text('Please enter the home address.'), findsOneWidget);
    expect(find.text('Enter a valid 6-digit PIN code.'), findsOneWidget);
    expect(await PatientRepository().loadPatients(), isEmpty);

    Future<void> enterField(String key, String value) async {
      final field = find.byKey(ValueKey(key));
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }

    await enterField('profile-full-name', 'Riya Mehta');
    await enterField('profile-age', '31');
    await tester.ensureVisible(find.text('Female'));
    await tester.tap(find.text('Female'));
    await enterField('profile-mobile-number', '9876543210');
    await enterField('profile-address', '15 Test Road');
    await enterField('profile-pin-code', '560001');
    await tester.ensureVisible(
      find.byKey(const ValueKey('patient-profile-continue')),
    );
    await tester.tap(find.byKey(const ValueKey('patient-profile-continue')));
    await _pumpPatientSelectionPage(tester);

    expect(find.text('Who is this test for?'), findsOneWidget);
    expect(await PatientRepository().loadPatients(), isEmpty);
    final savedPatient = Patient.fromApi(
      _activePatientsApiService.patients.single,
    );
    final savedPatientCard = find.byKey(
      ValueKey('patient-card-${savedPatient.id}'),
    );
    expect(savedPatient.name, 'Riya Mehta');
    expect(savedPatient.gender, 'Female');
    expect(savedPatient.mobileNumber, '9876543210');
    expect(savedPatientCard, findsOneWidget);
    expect(
      tester.widget<Container>(savedPatientCard).decoration,
      isA<BoxDecoration>().having(
        (decoration) => decoration.color,
        'selected color',
        AppColors.softTeal,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('patient-selection-continue')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TestSelectionPage>(find.byType(TestSelectionPage))
          .patient
          .id,
      savedPatient.id,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await _pumpFor(tester, const Duration(milliseconds: 350));
    await tester.ensureVisible(find.text('Book a Test').first);
    await tester.tap(find.text('Book a Test').first);
    await _pumpPatientSelectionPage(tester);
    expect(find.text('Riya Mehta'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MyApp(
        patientApiService: _activePatientsApiService,
        catalogueApiService: FakeCatalogueApiService(),
        userApiService: FakeUserApiService(),
      ),
    );
    await tester.pump();
    await _navigateToDashboard(tester);
    await tester.ensureVisible(find.text('Book a Test').first);
    await tester.tap(find.text('Book a Test').first);
    await _pumpPatientSelectionPage(tester);
    expect(find.text('Riya Mehta'), findsOneWidget);
  });

  testWidgets('Test selection page scrolls on a compact viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    _seedSavedPatientFixtures();
    await _startDashboard(tester);
    await tester.ensureVisible(find.text('Book a Test').first);
    await tester.tap(find.text('Book a Test').first);
    await _pumpPatientSelectionPage(tester);
    await tester.tap(find.byKey(const ValueKey('patient-card-ankur-chauhan')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('patient-selection-continue')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(TestSelectionPage),
        matching: find.byType(SingleChildScrollView),
      ),
      findsWidgets,
    );
    await tester.ensureVisible(find.text('SELECT PAYMENT MODE'));
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.ensureVisible(
      find.byKey(const ValueKey('time-slot-dropdown')),
    );
    await tester.tap(find.byKey(const ValueKey('time-slot-dropdown')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('booking-select-date')), findsOneWidget);
    expect(find.text('9 - 10 AM'), findsOneWidget);
    expect(find.text('2 - 3 PM'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('booking-time-slot-option-slot-2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('booking-time-slot-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('2 - 3 PM'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('coupon entry reports that backend validation is unavailable', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'patient-coupon-ui',
            name: 'Riya Mehta',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: FakeCatalogueApiService(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final diagnosticGroup = find.byKey(const ValueKey('test-card-group-1'));
    await tester.tap(diagnosticGroup);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('booking-option-blood-test')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('booking-option-confirm')));
    await tester.pumpAndSettle();

    final couponField = find.byKey(const ValueKey('coupon-code-field'));
    await tester.ensureVisible(couponField);
    await tester.enterText(couponField, 'ANY-CODE');
    await tester.pump();
    final applyButton = find.byKey(const ValueKey('coupon-apply'));
    await tester.ensureVisible(applyButton);
    await tester.tap(applyButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('no coupon API is configured'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('booking-total'))).data,
      '₹400',
    );
    await tester.tap(find.byKey(const ValueKey('booking-validation-ok')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Log in opens password form and supports OTP validation', (
    WidgetTester tester,
  ) async {
    final authApiService = FakeAuthApiService();
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(
        authApiService: authApiService,
        userApiService: FakeUserApiService(),
      ),
    );
    await tester.tap(find.text('Log in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Welcome'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(LoginBrandHeader),
        matching: find.byKey(const ValueKey('xrai-logo')),
      ),
      findsOneWidget,
    );
    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter a valid 10-digit mobile number.'), findsOneWidget);
    expect(find.text('Enter your MPIN.'), findsOneWidget);

    await tester.tap(find.text('Login with OTP'));
    await tester.pump();
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Enter OTP'), findsNothing);

    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    expect(find.text('Enter a valid 10-digit mobile number.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '9876543210');
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    expect(find.text('Enter OTP'), findsOneWidget);
    expect(find.text('OTP'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);

    final otpField = find.byType(TextField).last;
    expect(
      tester.widget<TextField>(otpField).keyboardType,
      TextInputType.number,
    );
    expect(tester.widget<TextField>(otpField).maxLength, 6);
    final signInTap = find.ancestor(
      of: find.text('Sign in'),
      matching: find.byType(InkWell),
    );
    await tester.enterText(otpField, '1234');
    await tester.pump();
    expect(tester.widget<InkWell>(signInTap).onTap, isNull);
    await tester.enterText(otpField, '12345');
    await tester.pump();
    expect(tester.widget<InkWell>(signInTap).onTap, isNull);
    await tester.enterText(otpField, '999999');
    await tester.pump();
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Invalid OTP.'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);

    await tester.enterText(otpField, '012345');
    await tester.pump();
    expect(tester.widget<InkWell>(signInTap).onTap, isNotNull);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await _pumpFor(tester, const Duration(milliseconds: 700));
    expect(find.text('Hello, Ankur 👋'), findsOneWidget);
    expect(find.text('Welcome'), findsNothing);
    expect(authApiService.loginOtpRequests, 1);
    expect(authApiService.otpLoginRequests, 2);
    expect(
      Navigator.of(tester.element(find.text('Hello, Ankur 👋'))).canPop(),
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login form scrolls on a compact viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Log in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Mobile Number'), findsOneWidget);
    await tester.ensureVisible(find.text('Sign in'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Forgot MPIN sends OTP and updates the MPIN', (
    WidgetTester tester,
  ) async {
    final authApiService = FakeAuthApiService();
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MyApp(authApiService: authApiService));
    await tester.tap(find.text('Log in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.ensureVisible(find.text('Forgot MPIN?'));
    await tester.tap(find.text('Forgot MPIN?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Reset your MPIN'), findsOneWidget);
    Future<Finder> forgotField(String key) async => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(TextField),
    );
    await tester.enterText(
      await forgotField('forgot-mpin-mobile-input'),
      '9876543210',
    );
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(authApiService.forgotMpinRequests, 1);
    expect(find.text('6-digit OTP'), findsOneWidget);
    final forgotOtpField = await forgotField('forgot-mpin-otp-input');
    final updateTap = find.ancestor(
      of: find.text('Update MPIN'),
      matching: find.byType(InkWell),
    );
    await tester.enterText(forgotOtpField, '0123');
    await tester.pump();
    expect(tester.widget<InkWell>(updateTap).onTap, isNull);
    await tester.enterText(forgotOtpField, '01234');
    await tester.pump();
    expect(tester.widget<InkWell>(updateTap).onTap, isNull);
    await tester.enterText(forgotOtpField, '012345');
    await tester.pump();
    expect(tester.widget<InkWell>(updateTap).onTap, isNotNull);
    expect(tester.widget<TextField>(forgotOtpField).controller?.text, '012345');
    await tester.enterText(await forgotField('forgot-mpin-new-input'), '2468');
    await tester.enterText(
      await forgotField('forgot-mpin-confirm-input'),
      '2468',
    );
    await tester.ensureVisible(forgotOtpField);
    await tester.tap(forgotOtpField);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('MPIN updated'), findsOneWidget);
    expect(authApiService.forgotMpinRequests, 1);
    expect(authApiService.passwordUpdateRequests, 1);
    expect(authApiService.lastPasswordResetOtp, '012345');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sign up link opens the full signup form', (
    WidgetTester tester,
  ) async {
    final authApiService = FakeAuthApiService();
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MyApp(authApiService: authApiService));
    await tester.tap(find.text('Log in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final signUpLink = find.widgetWithText(TextButton, 'Sign up');
    await tester.ensureVisible(signUpLink);
    await tester.tap(signUpLink);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byKey(const ValueKey('signup-title')), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Saved addresses can be added, edited, selected and deleted', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'patient-addresses',
            name: 'Anita Rao',
            homeAddress: '14 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: FakeCatalogueApiService(),
        ),
      ),
    );

    final changeAddress = find.text('Change address');
    await tester.ensureVisible(changeAddress);
    await tester.tap(changeAddress);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-new-address')));
    await tester.pumpAndSettle();

    Future<void> enterAddressField(String key, String value) async {
      final field = find.byKey(ValueKey(key));
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }

    await enterAddressField('address-house-number', 'Flat 7');
    await enterAddressField('address-street', 'Market Road');
    await enterAddressField('address-area', 'Central Area');
    await enterAddressField('address-city', 'Bengaluru');
    await enterAddressField('address-state', 'Karnataka');
    await enterAddressField('address-pin-code', '560001');
    await tester.tap(find.byKey(const ValueKey('address-label')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Work').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('save-address')));
    await tester.pumpAndSettle();

    expect(find.text('Work'), findsWidgets);
    expect(find.textContaining('Flat 7, Market Road'), findsWidgets);
    await tester.tap(find.text('Work').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Flat 7, Market Road'), findsWidgets);

    await tester.tap(find.text('Change address'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Edit').first);
    await tester.pumpAndSettle();
    await enterAddressField('address-street', 'Updated Market Road');
    await tester.tap(find.byKey(const ValueKey('save-address')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Flat 7, Updated Market Road'), findsWidgets);

    await tester.tap(find.widgetWithText(TextButton, 'Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-delete-address')));
    await tester.pumpAndSettle();
    expect(find.text('Work'), findsNothing);
    await tester.tap(
      find.byKey(
        const ValueKey('saved-address-patient-address-patient-addresses'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets(
    'Legacy Cash on Delivery booking is not used in catalogue phase',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final previousAppointmentCount = DashboardViewModel.appointments.length;
      final previousAppointment = DashboardViewModel.appointment;

      _seedSavedPatientFixtures();
      await _startDashboard(tester);
      await tester.ensureVisible(find.text('Book a Test').first);
      await tester.tap(find.text('Book a Test').first);
      await _pumpPatientSelectionPage(tester);
      await tester.tap(
        find.byKey(const ValueKey('patient-card-ankur-chauhan')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey('patient-selection-continue')),
      );
      await tester.pumpAndSettle();

      final codButton = find.byKey(const ValueKey('cash-on-delivery'));
      await tester.ensureVisible(codButton);
      await tester.tap(codButton);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(BookingValidationDialog.dialogKey),
          matching: find.text('Please select at least one test to continue.'),
        ),
        findsOneWidget,
      );
      expect(find.text('Booking confirmation'), findsNothing);
      tester.widget<ElevatedButton>(codButton).onPressed?.call();
      await tester.pump();
      expect(find.byKey(BookingValidationDialog.dialogKey), findsOneWidget);
      await tester.tap(find.byKey(BookingValidationDialog.okButtonKey));
      await tester.pumpAndSettle();
      expect(find.byType(TestSelectionPage), findsOneWidget);

      final xrayCard = find.byKey(const ValueKey('test-card-chest-x-ray'));
      await tester.ensureVisible(xrayCard);
      await tester.tap(xrayCard);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('xray-view-confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('test-card-blood-test')));
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const ValueKey('home-address-card')),
      );
      await tester.tap(find.byKey(const ValueKey('home-address-card')));
      await tester.pump();
      await tester.ensureVisible(codButton);
      await tester.tap(codButton);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(BookingValidationDialog.dialogKey),
          matching: find.text(
            'Please select or add a home address to continue.',
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('Booking confirmation'), findsNothing);
      tester.widget<ElevatedButton>(codButton).onPressed?.call();
      await tester.pump();
      expect(find.byKey(BookingValidationDialog.dialogKey), findsOneWidget);
      await tester.tap(find.byKey(BookingValidationDialog.okButtonKey));
      await tester.pumpAndSettle();
      expect(find.byType(TestSelectionPage), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('home-address-card')),
      );
      await tester.tap(find.byKey(const ValueKey('home-address-card')));
      await tester.pump();
      await tester.ensureVisible(codButton);
      await tester.tap(codButton);
      await tester.pumpAndSettle();
      expect(
        find.text('Your booking has been confirmed successfully!'),
        findsOneWidget,
      );
      expect(find.text('Hello, Ankur 👋'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('confirm-cod-booking')));
      await _pumpFor(tester, const Duration(milliseconds: 350));
      expect(find.text('Hello, Ankur 👋'), findsOneWidget);
      expect(find.textContaining('Chest X-Ray (Digital)'), findsNWidgets(2));
      expect(find.textContaining('Double View X-Ray'), findsNWidgets(2));
      expect(find.textContaining('Blood Test'), findsNWidgets(3));
      expect(
        DashboardViewModel.appointments.first.location,
        contains('Flat 402, Tower B, Palm Grove'),
      );
      expect(
        find.textContaining('Flat 402, Tower B, Palm Grove'),
        findsNWidgets(2),
      );
      expect(find.text('Home Collection Visit'), findsOneWidget);
      expect(find.text('9 - 10 AM'), findsNWidgets(2));
      expect(find.text('₹1,200'), findsOneWidget);
      expect(find.text('Cash on Delivery'), findsNWidgets(2));
      expect(find.text('Confirmed'), findsWidgets);
      expect(
        DashboardViewModel.appointments.length,
        previousAppointmentCount + 1,
      );
      expect(DashboardViewModel.appointments.last, previousAppointment);
      expect(DashboardViewModel.confirmedBookings.first.totalPrice, 1200);
      expect(
        DashboardViewModel.confirmedBookings.first.tests.map((test) => test.id),
        ['chest-x-ray', 'blood-test'],
      );
    },
    skip: true,
  );
}
