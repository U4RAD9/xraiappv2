import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/models/booking_details.dart';
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/models/user_profile.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/features/dashboard/viewmodels/dashboard_view_model.dart';
import 'package:xraiappv2/features/dashboard/views/pages/dashboard_page.dart';
import 'package:xraiappv2/features/dashboard/views/pages/profile_details_page.dart';

import 'helpers/fake_auth_services.dart';
import 'helpers/fake_booking_api_service.dart';
import 'helpers/fake_user_api_service.dart';

const _initialProfile = UserProfile(
  id: 'user-1',
  fullName: 'Ankur Sharma',
  email: 'ankur@example.com',
  gender: 'MALE',
  age: 24,
  mobileNumber: '9876543210',
);

void main() {
  test(
    'profile loading exposes its loading state and then the API data',
    () async {
      final service = _DelayedUserApiService();
      final viewModel = DashboardViewModel(
        userApiService: service,
        tokenStorage: _tokenStore(),
      );

      final load = viewModel.loadProfile();
      expect(viewModel.isProfileLoading, isTrue);
      service.completer.complete(_initialProfile);
      await load;

      expect(viewModel.isProfileLoading, isFalse);
      expect(viewModel.hasLoadedProfile, isTrue);
      expect(viewModel.profile.name, 'Ankur Sharma');
      viewModel.dispose();
    },
  );

  test('profile error can be retried', () async {
    final service = FakeUserApiService()..loadFailure = 'Temporary failure';
    final viewModel = DashboardViewModel(
      userApiService: service,
      tokenStorage: _tokenStore(),
    );

    await viewModel.loadProfile();
    expect(viewModel.profileError, isNotNull);
    expect(viewModel.hasLoadedProfile, isFalse);

    service.loadFailure = null;
    await viewModel.loadProfile();

    expect(viewModel.profileError, isNull);
    expect(viewModel.hasLoadedProfile, isTrue);
    expect(service.loadRequests, 2);
    viewModel.dispose();
  });

  test(
    'profile update sends changed values only and updates greeting data',
    () async {
      final service = FakeUserApiService();
      final tokenStore = _tokenStore();
      final viewModel = DashboardViewModel(
        userApiService: service,
        tokenStorage: tokenStore,
      );
      await viewModel.loadProfile();

      await viewModel.updateProfile({
        'fullName': 'New Name',
        'email': 'ankur@example.com',
        'age': 24,
      });

      expect(service.updateRequests, [
        {'fullName': 'New Name'},
      ]);
      expect(viewModel.profile.name, 'New Name');
      expect(tokenStore.userInfo?.fullName, 'New Name');
      expect(tokenStore.userInfo?.age, 24);
      expect(tokenStore.userInfo?.gender, 'MALE');
      viewModel.dispose();
    },
  );

  testWidgets('personal information screen shows the loaded profile', (
    tester,
  ) async {
    final viewModel = DashboardViewModel(
      userApiService: FakeUserApiService(),
      tokenStorage: _tokenStore(),
    );
    await viewModel.loadProfile();

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileDetailsPage(
          viewModel: viewModel,
          onEditProfile: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ankur Sharma'), findsWidgets);
    expect(find.text('ankur@example.com'), findsWidgets);
    expect(find.text('9876543210'), findsWidgets);
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('Edit Profile'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    viewModel.dispose();
  });

  testWidgets('drawer opens profile details and its edit form', (tester) async {
    await _showDashboard(
      tester,
      userApiService: FakeUserApiService(),
      tokenStorage: _tokenStore(),
    );

    await tester.tap(find.byKey(const ValueKey('dashboard-profile-tab')));
    await _pumpFor(tester, const Duration(milliseconds: 400));
    await tester.tap(find.text('Personal Information'));
    await _pumpFor(tester, const Duration(milliseconds: 400));

    expect(find.text('Ankur Sharma'), findsWidgets);
    expect(find.text('ankur@example.com'), findsWidgets);
    expect(find.text('9876543210'), findsWidgets);
    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('Age'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('personal-information-edit')));
    await _pumpFor(tester, const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('profile-save')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('profile form validates fields and disables invalid saves', (
    tester,
  ) async {
    await _showEditForm(tester);

    await _enterProfileText(tester, 'profile-email', 'invalid-email');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    _expectSaveDisabled(tester);

    await _enterProfileText(tester, 'profile-email', '');
    await _enterProfileText(tester, 'profile-age', '0');
    expect(find.text('Enter an age from 1 to 120.'), findsOneWidget);
    _expectSaveDisabled(tester);

    await _enterProfileText(tester, 'profile-age', '121');
    expect(find.text('Enter an age from 1 to 120.'), findsOneWidget);
    _expectSaveDisabled(tester);

    await _enterProfileText(tester, 'profile-age', '24');
    await _enterProfileText(tester, 'profile-full-name', '');
    expect(find.text('Enter your full name.'), findsOneWidget);
    _expectSaveDisabled(tester);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('profile save failure preserves the edited input', (
    tester,
  ) async {
    final service = FakeUserApiService()
      ..updateFailure = 'Server rejected update';
    await _showEditForm(tester, userApiService: service);

    await _enterProfileText(tester, 'profile-full-name', 'Input To Keep');
    await tester.ensureVisible(find.byKey(const ValueKey('profile-save')));
    await tester.tap(find.byKey(const ValueKey('profile-save')));
    await _pumpFor(tester, const Duration(milliseconds: 400));

    expect(find.text('Server rejected update'), findsOneWidget);
    expect(
      (tester.widget<TextFormField>(
        find.byKey(const ValueKey('profile-full-name')),
      )).controller?.text,
      'Input To Keep',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('successful profile save updates the dashboard greeting', (
    tester,
  ) async {
    final service = FakeUserApiService();
    final tokenStore = _tokenStore();
    await _showDashboard(
      tester,
      userApiService: service,
      tokenStorage: tokenStore,
    );

    await _openProfileEditor(tester);
    await _enterProfileText(tester, 'profile-full-name', 'New Name');
    await tester.ensureVisible(find.byKey(const ValueKey('profile-save')));
    await tester.tap(find.byKey(const ValueKey('profile-save')));
    await _pumpFor(tester, const Duration(milliseconds: 400));

    expect(find.text('Profile updated'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await _pumpFor(tester, const Duration(milliseconds: 400));
    expect(find.text('Hello, New 👋'), findsOneWidget);
    expect(tokenStore.userInfo?.fullName, 'New Name');
    expect(service.updateRequests.single, {'fullName': 'New Name'});
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('profile gender selection is sent in API format', (tester) async {
    final service = FakeUserApiService();
    final tokenStore = _tokenStore();
    await _showDashboard(
      tester,
      userApiService: service,
      tokenStorage: tokenStore,
    );

    await _openProfileEditor(tester);
    await tester.tap(find.text('Others'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('profile-save')));
    await _pumpFor(tester, const Duration(milliseconds: 400));

    expect(service.updateRequests.single, {'gender': 'OTHER'});
    expect(tokenStore.userInfo?.gender, 'OTHER');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

FakeAuthTokenStore _tokenStore() => FakeAuthTokenStore()
  ..userInfo = const StoredUserInfo(
    userId: 'user-1',
    fullName: 'Ankur Sharma',
    userType: 'Patient',
    age: 24,
    gender: 'MALE',
  );

Future<void> _showEditForm(
  WidgetTester tester, {
  FakeUserApiService? userApiService,
}) async {
  await _showDashboard(
    tester,
    userApiService: userApiService ?? FakeUserApiService(),
    tokenStorage: _tokenStore(),
  );
  await _openProfileEditor(tester);
}

Future<void> _showDashboard(
  WidgetTester tester, {
  required FakeUserApiService userApiService,
  required FakeAuthTokenStore tokenStorage,
}) async {
  tester.view.physicalSize = const Size(420, 850);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: DashboardPage(
        userApiService: userApiService,
        bookingApiService: _EmptyDashboardBookingApiService(),
        tokenStorage: tokenStorage,
      ),
    ),
  );
  await _pumpFor(tester, const Duration(milliseconds: 500));
}

Future<void> _openProfileEditor(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('dashboard-profile-tab')));
  await _pumpFor(tester, const Duration(milliseconds: 400));
  await tester.tap(find.byKey(const ValueKey('dashboard-edit-profile')));
  await _pumpFor(tester, const Duration(milliseconds: 400));
  expect(find.text('Edit Profile'), findsWidgets);
}

Future<void> _pumpFor(WidgetTester tester, Duration duration) async {
  await tester.pump();
  await tester.pump(duration);
}

Future<void> _enterProfileText(
  WidgetTester tester,
  String field,
  String value,
) async {
  await tester.enterText(find.byKey(ValueKey(field)), value);
  await tester.pump();
}

void _expectSaveDisabled(WidgetTester tester) {
  expect(
    tester
        .widget<ElevatedButton>(find.byKey(const ValueKey('profile-save')))
        .onPressed,
    isNull,
  );
}

class _DelayedUserApiService extends FakeUserApiService {
  final completer = Completer<UserProfile>();

  @override
  Future<UserProfile> getSavedProfile() => completer.future;
}

class _EmptyDashboardBookingApiService extends FakeBookingApiService {
  @override
  Future<List<BookingSummary>> getPatientBookings(String userId) async => [];

  @override
  Future<BookingDetails> getBookingDetails(String bookingId) async =>
      const BookingDetails();
}
