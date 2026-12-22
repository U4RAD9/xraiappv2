import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/models/time_slot.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/views/pages/test_selection_page.dart';

import 'helpers/fake_catalogue_api_service.dart';

void main() {
  testWidgets('time slots are grouped into responsive shift sections', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'patient-shifts',
            name: 'Anita Rao',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: _ShiftSlotsCatalogueApiService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('time-slot-dropdown')),
    );
    await tester.tap(find.byKey(const ValueKey('time-slot-dropdown')));
    await tester.pumpAndSettle();

    for (final shift in ['morning', 'afternoon', 'evening']) {
      expect(
        find.byKey(ValueKey('booking-time-slot-shift-$shift-shift')),
        findsOneWidget,
      );
    }
    for (final slot in [
      '9 - 10 AM',
      '10 - 11 AM',
      '11 AM - 12 PM',
      '12 - 1 PM',
      '1 - 2 PM',
      '2 - 3 PM',
      '3 - 4 PM',
      '5 - 6 PM',
      '6 - 7 PM',
      '7 - 8 PM',
      '8 - 9 PM',
    ]) {
      expect(find.text(slot), findsOneWidget);
    }

    expect(
      tester
          .getSize(
            find.byKey(const ValueKey('booking-time-slot-option-afternoon-4')),
          )
          .width,
      greaterThan(
        tester
            .getSize(
              find.byKey(
                const ValueKey('booking-time-slot-option-afternoon-1'),
              ),
            )
            .width,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('catalogue tests show server prices and date-specific slots', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'patient-1',
            name: 'Anita Rao',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: FakeCatalogueApiService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Diagnostics'), findsOneWidget);
    expect(find.text('Chest X-Ray'), findsNothing);
    expect(find.text('₹800'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('test-card-group-1')));
    await tester.pumpAndSettle();
    expect(find.text('SELECT OPTION'), findsOneWidget);
    expect(find.text('Chest X-Ray'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('booking-option-chest-x-ray')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('booking-option-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('₹800'), findsWidgets);

    await tester.ensureVisible(
      find.byKey(const ValueKey('time-slot-dropdown')),
    );
    await tester.tap(find.byKey(const ValueKey('time-slot-dropdown')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('booking-select-date')), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('booking-time-slot-option-slot-2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('booking-time-slot-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('2 - 3 PM'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _ShiftSlotsCatalogueApiService extends FakeCatalogueApiService {
  @override
  Future<List<TimeSlot>> getSlots(DateTime date) async => const [
    TimeSlot(slotId: 'morning-1', slotName: '9 - 10 AM'),
    TimeSlot(slotId: 'morning-2', slotName: '10 - 11 AM'),
    TimeSlot(slotId: 'morning-3', slotName: '11 AM - 12 PM'),
    TimeSlot(slotId: 'afternoon-1', slotName: '12 - 1 PM'),
    TimeSlot(slotId: 'afternoon-2', slotName: '1 - 2 PM'),
    TimeSlot(slotId: 'afternoon-3', slotName: '2 - 3 PM'),
    TimeSlot(slotId: 'afternoon-4', slotName: '3 - 4 PM'),
    TimeSlot(slotId: 'evening-1', slotName: '5 - 6 PM'),
    TimeSlot(slotId: 'evening-2', slotName: '6 - 7 PM'),
    TimeSlot(slotId: 'evening-3', slotName: '7 - 8 PM'),
    TimeSlot(slotId: 'evening-4', slotName: '8 - 9 PM'),
  ];
}
