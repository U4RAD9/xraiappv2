import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/models/service_group.dart';
import 'package:xraiappv2/api/models/service_item.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/viewmodels/test_selection_view_model.dart';
import 'package:xraiappv2/features/booking/views/pages/test_selection_page.dart';
import 'package:xraiappv2/features/booking/widgets/test_selection_card.dart';

import 'helpers/fake_catalogue_api_service.dart';

void main() {
  testWidgets('test selection page opens before requesting an unmatched city', (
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
            id: 'selection-without-address',
            name: 'Ankur Chauhan',
          ),
          catalogueApiService: FakeCatalogueApiService(
            servicesByGroup: const {
              'group-1': [
                ServiceItem(serviceId: 'blood-test', serviceName: 'Blood Test'),
              ],
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('What test do you need?'), findsOneWidget);
    final tile = find.byKey(const ValueKey('test-card-group-1'));
    expect(tile, findsOneWidget);
    expect(find.text('SELECT CITY'), findsNothing);

    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(tester.widget<TestSelectionCard>(tile).isSelected, isTrue);
    expect(find.text('SELECT CITY'), findsNothing);
  });

  testWidgets(
    'catalogue selections toggle independently and retain X-Ray views',
    (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final catalogueApiService = FakeCatalogueApiService(
        serviceGroups: const [
          ServiceGroup(
            serviceGroupId: 'group-xray',
            serviceGroupName: 'X-Ray',
            isActive: true,
          ),
          ServiceGroup(
            serviceGroupId: 'group-ecg',
            serviceGroupName: 'ECG',
            isActive: true,
          ),
          ServiceGroup(
            serviceGroupId: 'group-blood',
            serviceGroupName: 'Blood Test',
            isActive: true,
          ),
        ],
        servicesByGroup: const {
          'group-xray': [
            ServiceItem(serviceId: 'xray-single', serviceName: 'Single View'),
            ServiceItem(serviceId: 'xray-double', serviceName: 'Double View'),
            ServiceItem(serviceId: 'xray-three', serviceName: 'Three View'),
            ServiceItem(serviceId: 'xray-four', serviceName: 'Four View'),
          ],
          'group-ecg': [
            ServiceItem(serviceId: 'ecg-12-lead', serviceName: 'ECG (12 Lead)'),
          ],
          'group-blood': [
            ServiceItem(serviceId: 'blood-test', serviceName: 'Blood Test'),
          ],
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TestSelectionPage(
            patient: const Patient(
              id: 'selection-test-patient',
              name: 'Ankur Chauhan',
              homeAddress: '12 Lake Road',
              pinCode: '560001',
            ),
            catalogueApiService: catalogueApiService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final xrayTile = find.byKey(const ValueKey('test-card-group-xray'));
      final ecgTile = find.byKey(const ValueKey('test-card-group-ecg'));
      final bloodTile = find.byKey(const ValueKey('test-card-group-blood'));

      await tester.tap(ecgTile);
      await tester.pumpAndSettle();
      expect(tester.widget<TestSelectionCard>(ecgTile).isSelected, isTrue);
      expect(find.text('SELECT VIEW'), findsNothing);

      await tester.tap(bloodTile);
      await tester.pumpAndSettle();
      expect(tester.widget<TestSelectionCard>(ecgTile).isSelected, isTrue);
      expect(tester.widget<TestSelectionCard>(bloodTile).isSelected, isTrue);

      await tester.tap(ecgTile);
      await tester.pumpAndSettle();
      expect(tester.widget<TestSelectionCard>(ecgTile).isSelected, isFalse);
      expect(tester.widget<TestSelectionCard>(bloodTile).isSelected, isTrue);

      await tester.tap(ecgTile);
      await tester.pumpAndSettle();
      await tester.tap(xrayTile);
      await tester.pumpAndSettle();
      expect(find.text('SELECT VIEW'), findsOneWidget);
      expect(find.text('Single View'), findsOneWidget);
      expect(find.text('Double View'), findsOneWidget);
      expect(find.text('Three View'), findsNothing);
      expect(find.text('Four View'), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('booking-option-xray-single')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('booking-option-xray-double')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('booking-option-confirm')));
      await tester.pumpAndSettle();

      expect(tester.widget<TestSelectionCard>(xrayTile).isSelected, isTrue);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('booking-total'))).data,
        '₹2100',
      );

      await tester.tap(xrayTile);
      await tester.pumpAndSettle();
      for (final optionId in ['xray-single', 'xray-double']) {
        final option = find.byKey(ValueKey('booking-option-$optionId'));
        final material = find
            .descendant(of: option, matching: find.byType(Material))
            .first;
        expect(tester.widget<Material>(material).color, AppColors.softTeal);
      }

      await tester.tap(
        find.byKey(const ValueKey('booking-option-xray-single')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('booking-option-xray-double')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('booking-option-confirm')));
      await tester.pumpAndSettle();

      expect(tester.widget<TestSelectionCard>(xrayTile).isSelected, isFalse);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('booking-total'))).data,
        '₹900',
      );

      await tester.tap(ecgTile);
      await tester.pumpAndSettle();
      await tester.tap(bloodTile);
      await tester.pumpAndSettle();
      expect(tester.widget<TestSelectionCard>(ecgTile).isSelected, isFalse);
      expect(tester.widget<TestSelectionCard>(bloodTile).isSelected, isFalse);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('booking-total'))).data,
        '₹0',
      );
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'selected service stays selected while its price can be retried',
    () async {
      final failingPrices = {'blood-test'};
      final catalogueApiService = FakeCatalogueApiService(
        serviceGroups: const [
          ServiceGroup(
            serviceGroupId: 'group-blood',
            serviceGroupName: 'Blood Test',
            isActive: true,
          ),
        ],
        servicesByGroup: const {
          'group-blood': [
            ServiceItem(serviceId: 'blood-test', serviceName: 'Blood Test'),
          ],
        },
        failingPriceIds: failingPrices,
      );
      final viewModel = TestSelectionViewModel(
        patient: const Patient(
          id: 'selection-price-patient',
          name: 'Ankur Chauhan',
          homeAddress: '12 Lake Road',
          pinCode: '560001',
        ),
        catalogueApiService: catalogueApiService,
      );
      addTearDown(viewModel.dispose);

      await viewModel.loadCatalogue();
      await viewModel.selectServiceForGroup('group-blood', 'blood-test');
      expect(viewModel.isGroupSelected('group-blood'), isTrue);
      expect(viewModel.areSelectedPricesLoaded, isFalse);
      expect(
        viewModel.validateContinue(),
        'Please wait for selected test prices to load.',
      );

      failingPrices.clear();
      await viewModel.retryPricesForGroup('group-blood');
      expect(viewModel.areSelectedPricesLoaded, isTrue);
      expect(viewModel.selectedTests.single.groupId, 'group-blood');
      expect(viewModel.totalPrice, 400);
    },
  );

  testWidgets('a failed price keeps its tile selected and exposes Retry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final failingPrices = {'blood-test'};
    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'selection-retry-patient',
            name: 'Ankur Chauhan',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: FakeCatalogueApiService(
            serviceGroups: const [
              ServiceGroup(
                serviceGroupId: 'group-blood',
                serviceGroupName: 'Blood Test',
                isActive: true,
              ),
            ],
            servicesByGroup: const {
              'group-blood': [
                ServiceItem(serviceId: 'blood-test', serviceName: 'Blood Test'),
              ],
            },
            failingPriceIds: failingPrices,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bloodTile = find.byKey(const ValueKey('test-card-group-blood'));
    await tester.tap(bloodTile);
    await tester.pumpAndSettle();
    expect(tester.widget<TestSelectionCard>(bloodTile).isSelected, isTrue);
    expect(
      find.descendant(of: bloodTile, matching: find.text('Retry')),
      findsOneWidget,
    );
    final continueButton = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey('booking-continue')),
    );
    expect(continueButton.onPressed, isNull);

    failingPrices.clear();
    await tester.tap(
      find.descendant(of: bloodTile, matching: find.text('Retry')),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TestSelectionCard>(bloodTile).isSelected, isTrue);
    expect(find.text('₹400'), findsWidgets);
    expect(
      tester
          .widget<ElevatedButton>(
            find.byKey(const ValueKey('booking-continue')),
          )
          .onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });
}
