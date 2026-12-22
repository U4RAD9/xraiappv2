import 'package:flutter/material.dart';
import 'dart:async';

import 'package:xraiappv2/api/api_client.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/api/services/catalogue_api_service.dart';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/api/services/user_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/core/theme/app_theme.dart';
import 'package:xraiappv2/features/auth/models/registration_verification.dart';
import 'package:xraiappv2/features/auth/views/pages/forgot_password_page.dart';
import 'package:xraiappv2/features/auth/views/pages/enter_patient_details_page.dart';
import 'package:xraiappv2/features/auth/views/pages/login_page.dart';
import 'package:xraiappv2/features/auth/views/pages/registration_mobile_page.dart';
import 'package:xraiappv2/features/auth/views/pages/registration_otp_page.dart';
import 'package:xraiappv2/features/auth/viewmodels/signup_view_model.dart';
import 'package:xraiappv2/features/dashboard/views/pages/dashboard_page.dart';
import 'package:xraiappv2/features/auth/views/pages/welcome_page.dart';
import 'package:xraiappv2/features/auth/services/logout_service.dart';
import 'package:xraiappv2/features/ai_vitals/views/pages/ai_vitals_page.dart';
import 'package:xraiappv2/features/ai_vitals/views/pages/ai_vitals_patient_selection_page.dart';
import 'package:xraiappv2/features/ai_vitals/views/pages/ai_vitals_web_view_page.dart';
import 'package:xraiappv2/features/ai_vitals/models/ai_vitals_launch_request.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/booking_flow_arguments.dart';
import 'package:xraiappv2/features/booking/views/pages/booking_review_page.dart';
import 'package:xraiappv2/features/booking/views/pages/health_packages_page.dart';
import 'package:xraiappv2/features/booking/views/pages/quick_patient_profile_page.dart';
import 'package:xraiappv2/features/booking/views/pages/select_patient_page.dart';
import 'package:xraiappv2/features/booking/views/pages/test_selection_page.dart';

void main() {
  runApp(const MyApp());
}

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class _RouteNameObserver extends NavigatorObserver {
  String? currentRouteName;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    currentRouteName = route.settings.name;
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    currentRouteName = previousRoute?.settings.name;
    super.didPop(route, previousRoute);
  }
}

void _returnToWelcome({
  required AuthApiService authApiService,
  required AuthTokenStore tokenStorage,
  required bool sessionExpired,
}) {
  final navigator = appNavigatorKey.currentState;
  if (navigator == null) return;
  unawaited(
    navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => WelcomePage(
          authApiService: authApiService,
          tokenStorage: tokenStorage,
        ),
      ),
      (route) => false,
    ),
  );
  if (sessionExpired) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = appNavigatorKey.currentContext;
      if (context == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session expired. Please log in again.')),
      );
    });
  }
}

class MyApp extends StatelessWidget {
  const MyApp({
    this.authApiService,
    this.patientApiService,
    this.catalogueApiService,
    this.bookingApiService,
    this.userApiService,
    this.tokenStorage,
    this.logoutService,
    super.key,
  });

  final AuthApiService? authApiService;
  final PatientsApiService? patientApiService;
  final CatalogueApiService? catalogueApiService;
  final BookingApiService? bookingApiService;
  final UserApiService? userApiService;
  final AuthTokenStore? tokenStorage;
  final LogoutService? logoutService;

  @override
  Widget build(BuildContext context) {
    final tokenStore = tokenStorage ?? TokenStorage.shared;
    final routeObserver = _RouteNameObserver();
    final authService =
        authApiService ?? AuthApiService(tokenStorage: tokenStore);
    final patientsService = patientApiService ?? PatientsApiService();
    final catalogueService = catalogueApiService ?? CatalogueApiService();
    final bookingService = bookingApiService ?? BookingApiService();
    final userService =
        userApiService ?? UserApiService(tokenStorage: tokenStore);
    final logoutService =
        this.logoutService ??
        LogoutService(
          tokenStorage: tokenStore,
          onLoggedOut: ({required sessionExpired}) async {
            _returnToWelcome(
              authApiService: authService,
              tokenStorage: tokenStore,
              sessionExpired: sessionExpired,
            );
          },
        );
    ApiClient.shared.setUnauthorizedHandler(
      () => logoutService.logout(sessionExpired: true),
    );
    return MaterialApp(
      title: 'XRAi Digital',
      theme: AppTheme.light,
      navigatorKey: appNavigatorKey,
      home: WelcomePage(authApiService: authService, tokenStorage: tokenStore),
      navigatorObservers: [routeObserver],
      routes: {
        AppRoutes.dashboard: (context) => DashboardPage(
          userApiService: userService,
          bookingApiService: bookingService,
          tokenStorage: tokenStore,
          logoutService: logoutService,
        ),
        AppRoutes.login: (context) => LoginPage(authApiService: authService),
        AppRoutes.forgotPassword: (context) {
          final mobile = ModalRoute.of(context)?.settings.arguments;
          return ForgotPasswordPage(
            initialMobile: mobile is String ? mobile : '',
            authApiService: authService,
          );
        },
        AppRoutes.signupMobile: (context) =>
            RegistrationMobilePage(authApiService: authService),
        AppRoutes.signupOtp: (context) {
          final signupData = ModalRoute.of(context)?.settings.arguments;
          if (signupData is! SignupFormData) {
            return RegistrationMobilePage(authApiService: authService);
          }
          return RegistrationOtpPage(
            signupData: signupData,
            authApiService: authService,
            patientsApiService: patientsService,
          );
        },
        AppRoutes.enterPatientDetails: (context) {
          final registration = ModalRoute.of(context)?.settings.arguments;
          if (registration is! RegistrationVerification) {
            return RegistrationMobilePage(authApiService: authService);
          }
          return EnterPatientDetailsPage(
            registration: registration,
            authApiService: authService,
            patientsApiService: patientsService,
          );
        },
        AppRoutes.selectPatient: (context) {
          final arguments = ModalRoute.of(context)?.settings.arguments;
          return SelectPatientPage(
            patientsApiService: patientsService,
            bookingFlowArguments: arguments is BookingFlowArguments
                ? arguments
                : const BookingFlowArguments(),
          );
        },
        AppRoutes.healthPackages: (context) {
          final arguments = ModalRoute.of(context)?.settings.arguments;
          return HealthPackagesPage(
            catalogueApiService: catalogueService,
            initialSelection: arguments is BookingFlowArguments
                ? arguments
                : const BookingFlowArguments(),
          );
        },
        AppRoutes.aiVitalsPatientSelection: (context) =>
            const AiVitalsPatientSelectionPage(),
        AppRoutes.aiVitals: (context) {
          final patient = ModalRoute.of(context)?.settings.arguments;
          if (patient is! Patient) {
            throw ArgumentError.value(
              patient,
              'arguments',
              'A patient is required to open AI Vitals.',
            );
          }
          return AiVitalsPage(patient: patient);
        },
        AppRoutes.aiVitalsWebView: (context) {
          final launchRequest = ModalRoute.of(context)?.settings.arguments;
          if (launchRequest is! AiVitalsLaunchRequest) {
            throw ArgumentError.value(
              launchRequest,
              'arguments',
              'A signed AI Vitals launch request is required.',
            );
          }
          return AiVitalsWebViewPage(launchRequest: launchRequest);
        },
        AppRoutes.quickPatientProfile: (context) {
          final patient = ModalRoute.of(context)?.settings.arguments;
          if (patient is! Patient) {
            throw ArgumentError.value(
              patient,
              'arguments',
              'A patient is required to complete the patient profile.',
            );
          }
          return QuickPatientProfilePage(
            patient: patient,
            flow: PatientProfileFlow.booking,
          );
        },
        AppRoutes.selectTests: (context) {
          final arguments = ModalRoute.of(context)?.settings.arguments;
          final patient = arguments is BookingFlowArguments
              ? arguments.patient
              : arguments;
          if (patient is! Patient) {
            return SelectPatientPage(patientsApiService: patientsService);
          }
          return TestSelectionPage(
            patient: patient,
            catalogueApiService: catalogueService,
            initialSelectedTests: arguments is BookingFlowArguments
                ? arguments.selectedTests
                : const [],
            initialLocationId: arguments is BookingFlowArguments
                ? arguments.locationId
                : null,
            initialAddress: arguments is BookingFlowArguments
                ? arguments.initialAddress
                : null,
            scrollToSummary: arguments is BookingFlowArguments
                ? arguments.scrollToSummary
                : false,
          );
        },
        AppRoutes.bookingReview: (context) {
          final booking = ModalRoute.of(context)?.settings.arguments;
          if (booking is! BookingDetails) {
            throw ArgumentError.value(
              booking,
              'arguments',
              'Booking details are required for the next step.',
            );
          }
          return BookingReviewPage(
            booking: booking,
            bookingApiService: bookingService,
          );
        },
      },
      onGenerateRoute: (settings) {
        if (settings.name == AppRoutes.addPatient) {
          final existingPatient = settings.arguments;
          final isFromAiVitals =
              routeObserver.currentRouteName ==
              AppRoutes.aiVitalsPatientSelection;
          if (existingPatient != null && existingPatient is! Patient) {
            throw ArgumentError.value(
              existingPatient,
              'arguments',
              'A patient is required to edit patient details.',
            );
          }
          return MaterialPageRoute<Patient>(
            settings: settings,
            builder: (context) => QuickPatientProfilePage(
              patient: existingPatient is Patient
                  ? existingPatient
                  : const Patient(id: 'new-patient', name: ''),
              flow: existingPatient is Patient
                  ? PatientProfileFlow.editPatient
                  : isFromAiVitals
                  ? PatientProfileFlow.aiVitals
                  : PatientProfileFlow.addNewPatient,
              patientsApiService: patientsService,
              savePatientLocally: isFromAiVitals,
            ),
          );
        }
        return null;
      },
    );
  }
}
