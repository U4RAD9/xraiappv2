import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/api/user_downloaded_file_cache.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/auth/services/logout_service.dart';
import 'package:xraiappv2/features/auth/views/pages/welcome_page.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/repositories/patient_repository.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';
import 'package:xraiappv2/features/dashboard/views/pages/dashboard_page.dart';
import 'package:xraiappv2/main.dart';

import 'helpers/fake_auth_services.dart';
import 'helpers/fake_catalogue_api_service.dart';
import 'helpers/fake_booking_api_service.dart';
import 'helpers/fake_user_api_service.dart';

void main() {
  test('logout cache deletes tracked user downloads only', () async {
    SharedPreferences.setMockInitialValues({});
    final directory = await Directory.systemTemp.createTemp('xrai-logout-');
    addTearDown(() => directory.delete(recursive: true));
    final download = File('${directory.path}\\report.pdf');
    final unrelated = File('${directory.path}\\notes.txt');
    await download.writeAsBytes([1, 2, 3]);
    await unrelated.writeAsString('keep');

    await UserDownloadedFileCache.record(download);
    await UserDownloadedFileCache.clear(
      directoryProvider: () async => directory,
    );

    expect(await download.exists(), isFalse);
    expect(await unrelated.exists(), isTrue);
  });

  testWidgets(
    'Cancel and outside dismiss logout without clearing the session',
    (tester) async {
      final storage = _loggedInStorage();
      await _showDashboard(tester, storage: storage);

      await _openLogout(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(storage.token, 'active-token');
      expect(storage.userInfo?.userId, 'user-42');
      await tester.tap(find.byKey(const ValueKey('dashboard-profile-close')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await _openLogout(tester);
      await tester.tapAt(const Offset(8, 8));
      await tester.pump(const Duration(milliseconds: 500));
      expect(storage.token, 'active-token');
      expect(storage.userInfo?.fullName, 'Test User');
      expect(find.byType(DashboardPage), findsOneWidget);
    },
  );

  testWidgets(
    'Logout clears user data and state, replaces navigation stack, and keeps auth actions available',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        PatientRepository.storageKey: jsonEncode([
          {'id': 'patient-1', 'name': 'Old Patient', 'age': 20},
        ]),
      });
      final storage = _loggedInStorage();
      final logoutService = LogoutService(
        tokenStorage: storage,
        clearDownloadedFiles: () async {},
        onLoggedOut: ({required sessionExpired}) async {
          appNavigatorKey.currentState!.pushAndRemoveUntil<void>(
            MaterialPageRoute<void>(
              builder: (_) => WelcomePage(
                authApiService: FakeAuthApiService(),
                tokenStorage: storage,
              ),
            ),
            (_) => false,
          );
        },
      );
      DashboardViewModel.confirmBooking(_bookingDetails());
      await _showDashboard(
        tester,
        storage: storage,
        logoutService: logoutService,
      );

      await _openLogout(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Logout'),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      await tester.pump(const Duration(milliseconds: 800));

      expect(storage.token, isNull);
      expect(storage.partnerToken, isNull);
      expect(storage.userInfo, isNull);
      expect(DashboardViewModel.appointments, isEmpty);
      expect(DashboardViewModel.confirmedBookings, isEmpty);
      expect(
        (await SharedPreferences.getInstance()).getString(
          PatientRepository.storageKey,
        ),
        isNull,
      );
      expect(find.byType(WelcomePage), findsOneWidget);
      expect(find.byType(DashboardPage), findsNothing);
      expect(appNavigatorKey.currentState!.canPop(), isFalse);

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(WelcomePage), findsOneWidget);
      expect(appNavigatorKey.currentState!.canPop(), isFalse);

      await tester.tap(find.text('Log in'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('Enter your Mobile Number'), findsOneWidget);
    },
  );
}

FakeAuthTokenStore _loggedInStorage() => FakeAuthTokenStore()
  ..token = 'active-token'
  ..partnerToken = 'partner-token'
  ..userInfo = const StoredUserInfo(
    userId: 'user-42',
    fullName: 'Test User',
    userType: 'Patient',
    age: 30,
    gender: 'FEMALE',
  );

Future<void> _showDashboard(
  WidgetTester tester, {
  required FakeAuthTokenStore storage,
  LogoutService? logoutService,
}) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final token = storage.token;
  storage.token = null;
  await tester.pumpWidget(
    MyApp(
      authApiService: FakeAuthApiService(),
      patientApiService: FakePatientsApiService(),
      catalogueApiService: FakeCatalogueApiService(),
      bookingApiService: _EmptyBookingApiService(),
      userApiService: FakeUserApiService(),
      tokenStorage: storage,
      logoutService: logoutService,
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  storage.token = token;
  appNavigatorKey.currentState!.pushNamed<void>(AppRoutes.dashboard);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _openLogout(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('dashboard-profile-button')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.ensureVisible(find.byKey(const ValueKey('dashboard-logout')));
  await tester.tap(find.byKey(const ValueKey('dashboard-logout')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
  expect(find.text('Are you sure you want to log out?'), findsOneWidget);
}

BookingDetails _bookingDetails() => BookingDetails(
  patient: const Patient(id: 'patient-1', name: 'Test User'),
  tests: const [],
  totalPrice: 0,
  location: VisitLocation.homeVisit,
  locationId: '',
  timeSlot: '',
  slotId: '',
  date: DateTime(2026, 12, 18),
  paymentMode: PaymentMode.cashOnDelivery,
);

class _EmptyBookingApiService extends FakeBookingApiService {
  @override
  Future<List<BookingSummary>> getPatientBookings(String userId) async => [];
}
