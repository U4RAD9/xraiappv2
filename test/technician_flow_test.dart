import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/features/technician/viewmodels/technician_jobs_view_model.dart';
import 'package:xraiappv2/features/technician/views/pages/patient_details_page.dart';
import 'package:xraiappv2/features/technician/views/pages/technician_jobs_page.dart';
import 'package:xraiappv2/features/technician/views/pages/technician_patient_reports_page.dart';
import 'package:xraiappv2/features/technician/views/pages/track_location_page.dart';

void main() {
  testWidgets(
    'Technician jobs retain selection through details and map screens',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final jobsViewModel = TechnicianJobsViewModel();
      addTearDown(jobsViewModel.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TechnicianJobsPage(viewModel: jobsViewModel)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TechnicianJobsPage), findsOneWidget);
      expect(find.text('Salahudheen P.'), findsOneWidget);
      expect(find.text('On Duty'), findsOneWidget);
      expect(find.text('Pending Jobs'), findsOneWidget);
      expect(find.text('Pay Pending'), findsOneWidget);
      expect(find.text('All Jobs (8)'), findsOneWidget);
      expect(find.text('Pending (3)'), findsOneWidget);
      expect(find.text('Completed (5)'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('technician-filter-completed')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull, reason: 'Technician jobs screen');

      await tester.tap(find.byKey(const ValueKey('technician-filter-pending')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('technician-job-JOB-43451')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('technician-job-JOB-43454')),
        findsNothing,
      );
      await tester.tap(
        find.byKey(const ValueKey('technician-filter-completed')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('technician-job-JOB-43454')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('technician-job-JOB-43451')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('technician-filter-all')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('technician-job-JOB-43451')),
      );
      await tester.tap(find.byKey(const ValueKey('technician-job-JOB-43451')));
      await tester.pumpAndSettle();
      expect(find.byType(PatientDetailsPage), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Patient details screen');
      expect(jobsViewModel.selectedJob?.id, 'JOB-43451');
      expect(
        tester
            .widget<PatientDetailsPage>(find.byType(PatientDetailsPage))
            .job
            .patient
            .bookingId,
        '43451',
      );
      expect(find.text('Rajesh Sharma'), findsOneWidget);
      expect(find.text('PRIORITY - NEXT UP'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('technician-patient-reports')),
      );
      await tester.tap(
        find.byKey(const ValueKey('technician-patient-reports')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TechnicianPatientReportsPage), findsOneWidget);
      expect(
        find.text('Reports for job JOB-43451 will appear here.'),
        findsOneWidget,
      );
      Navigator.of(
        tester.element(find.byType(TechnicianPatientReportsPage)),
      ).pop();
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('technician-track-location')),
      );
      await tester.tap(find.byKey(const ValueKey('technician-track-location')));
      await tester.pumpAndSettle();
      expect(find.byType(TrackLocationPage), findsOneWidget);
      expect(find.text('MAP'), findsOneWidget);
      expect(find.text('Map preview unavailable'), findsOneWidget);
      expect(find.textContaining('No route is being shown'), findsOneWidget);
      expect(find.text('PAID'), findsOneWidget);
      expect(find.textContaining('House #142, Block C'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('technician-map-navigate')));
      await tester.pump();
      expect(
        find.textContaining('coordinates are not configured'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('technician-map-back')));
      await tester.pumpAndSettle();
      expect(find.byType(PatientDetailsPage), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('technician-patient-details-back')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TechnicianJobsPage), findsOneWidget);
      expect(jobsViewModel.selectedJob?.id, 'JOB-43451');

      await tester.ensureVisible(
        find.byKey(const ValueKey('technician-job-JOB-43452')),
      );
      await tester.tap(find.byKey(const ValueKey('technician-job-JOB-43452')));
      await tester.pumpAndSettle();
      expect(find.byType(PatientDetailsPage), findsOneWidget);
      expect(find.text('Sunita Sharma'), findsOneWidget);
      expect(find.textContaining('43452'), findsOneWidget);
      expect(
        tester
            .widget<PatientDetailsPage>(find.byType(PatientDetailsPage))
            .job
            .id,
        'JOB-43452',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('technician flow fits a compact phone viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final jobsViewModel = TechnicianJobsViewModel();
    addTearDown(jobsViewModel.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TechnicianJobsPage(viewModel: jobsViewModel)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('technician-job-JOB-43451')),
    );
    await tester.tap(find.byKey(const ValueKey('technician-job-JOB-43451')));
    await tester.pumpAndSettle();
    expect(find.byType(PatientDetailsPage), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('technician-track-location')),
    );
    await tester.tap(find.byKey(const ValueKey('technician-track-location')));
    await tester.pumpAndSettle();
    expect(find.byType(TrackLocationPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
