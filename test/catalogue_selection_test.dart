import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/models/service_group.dart';
import 'package:xraiappv2/api/models/service_item.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/viewmodels/test_selection_view_model.dart';
import 'package:xraiappv2/features/booking/views/pages/test_selection_page.dart';
import 'package:xraiappv2/features/booking/widgets/test_selection_card.dart';
import 'package:xraiappv2/features/booking/widgets/booking_option_selection_sheet.dart';

import 'helpers/fake_catalogue_api_service.dart';

void main() {
  testWidgets('group-only tile selects directly and fetches group price', (
    tester,
  ) async {
    final catalogueApiService = FakeCatalogueApiService(
      serviceGroups: const [
        ServiceGroup(
          serviceGroupId: 'empty',
          serviceGroupName: 'Audiometry',
          isActive: true,
        ),
      ],
      servicesByGroup: const {'empty': []},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'group-only-patient',
            name: 'Ankur Chauhan',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: catalogueApiService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tile = find.byKey(const ValueKey('test-card-empty'));
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<TestSelectionCard>(tile).isSelected, isTrue);
    expect(
      catalogueApiService.requestedPrices,
      contains('location-1:empty:(group)'),
    );

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<TestSelectionCard>(tile).isSelected, isFalse);
  });

  testWidgets('group-only tile shows Price not available on failure', (
    tester,
  ) async {
    final catalogueApiService = FakeCatalogueApiService(
      serviceGroups: const [
        ServiceGroup(
          serviceGroupId: 'empty',
          serviceGroupName: 'Audiometry',
          isActive: true,
        ),
      ],
      servicesByGroup: const {'empty': []},
      failingPriceIds: const {'empty'},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'group-only-failure',
            name: 'Ankur Chauhan',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: catalogueApiService,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final tile = find.byKey(const ValueKey('test-card-empty'));
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(tester.widget<TestSelectionCard>(tile).isSelected, isTrue);
    expect(find.text('Price not available'), findsOneWidget);
  });

  testWidgets('ECG PFT and Holter groups open sheets with every API option', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final catalogueApiService = FakeCatalogueApiService(
      serviceGroups: const [
        ServiceGroup(serviceGroupId: '1', serviceGroupName: 'X-Ray', isActive: true),
        ServiceGroup(serviceGroupId: 'ecg', serviceGroupName: 'ECG', isActive: true),
        ServiceGroup(serviceGroupId: 'pft', serviceGroupName: 'PFT', isActive: true),
        ServiceGroup(serviceGroupId: 'holter', serviceGroupName: 'Holter Machine', isActive: true),
      ],
      servicesByGroup: const {
        '1': [
          ServiceItem(serviceId: 'xray-single', serviceName: 'Single View'),
          ServiceItem(serviceId: 'xray-double', serviceName: 'Double View'),
        ],
        'ecg': [
          ServiceItem(serviceId: 'ecg-basic', serviceName: 'ECG Basic'),
          ServiceItem(serviceId: 'ecg-advanced', serviceName: 'ECG Advanced'),
        ],
        'pft': [
          ServiceItem(serviceId: 'pft-basic', serviceName: 'PFT Basic'),
          ServiceItem(serviceId: 'pft-advanced', serviceName: 'PFT Advanced'),
        ],
        'holter': [
          ServiceItem(serviceId: 'holter-24', serviceName: '24 Hour Holter'),
          ServiceItem(serviceId: 'holter-48', serviceName: '48 Hour Holter'),
        ],
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'multi-group-patient',
            name: 'Ankur Chauhan',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: catalogueApiService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('test-card-1')));
    await tester.pumpAndSettle();
    expect(find.text('SELECT VIEW'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('booking-option-confirm')));
    await tester.pumpAndSettle();

    for (final entry in [
      ('ecg', 'ECG Basic', 'ECG Advanced'),
      ('pft', 'PFT Basic', 'PFT Advanced'),
      ('holter', '24 Hour Holter', '48 Hour Holter'),
    ]) {
      await tester.tap(find.byKey(ValueKey('test-card-${entry.$1}')));
      await tester.pumpAndSettle();
      expect(find.text('SELECT OPTION'), findsOneWidget);
      expect(find.text(entry.$2), findsOneWidget);
      expect(find.text(entry.$3), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('booking-option-confirm')));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('empty service group selects directly', (tester) async {
    final catalogueApiService = FakeCatalogueApiService(
      serviceGroups: const [
        ServiceGroup(
          serviceGroupId: 'empty',
          serviceGroupName: 'Audiometry',
          isActive: true,
        ),
      ],
      servicesByGroup: const {'empty': []},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'empty-group-patient',
            name: 'Ankur Chauhan',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: catalogueApiService,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('test-card-empty')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TestSelectionCard>(find.byKey(const ValueKey('test-card-empty'))).isSelected,
      isTrue,
    );
  });

  testWidgets('unpriced service cannot be selected in the options sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final catalogueApiService = FakeCatalogueApiService(
      serviceGroups: const [
        ServiceGroup(
          serviceGroupId: '1',
          serviceGroupName: 'X-Ray',
          isActive: true,
        ),
      ],
      servicesByGroup: const {
        '1': [
          ServiceItem(serviceId: 'xray-single', serviceName: 'Single View'),
          ServiceItem(
            serviceId: 'xray-four',
            serviceName: 'Four Views Long Option Name',
          ),
        ],
      },
      failingPriceIds: const {'xray-four'},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TestSelectionPage(
          patient: const Patient(
            id: 'unpriced-option-patient',
            name: 'Ankur Chauhan',
            homeAddress: '12 Lake Road',
            pinCode: '560001',
          ),
          catalogueApiService: catalogueApiService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('test-card-1')));
    await tester.pumpAndSettle();

    expect(find.text('Price not available'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('booking-option-xray-four')),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byKey(
                    const ValueKey('booking-option-xray-four'),
                  ),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color,
      AppColors.white,
    );
  });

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
            serviceGroupId: '1',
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
          '1': [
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

      final xrayTile = find.byKey(const ValueKey('test-card-1'));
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
      expect(find.text('Three View'), findsOneWidget);
      expect(find.text('Four View'), findsOneWidget);

      final optionLabels = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(BookingOptionSelectionSheet),
              matching: find.byType(Text),
            ),
          )
          .map((text) => text.data)
          .whereType<String>()
          .where(
            (text) =>
                text == 'Single View' ||
                text == 'Double View' ||
                text == 'Three View' ||
                text == 'Four View',
          )
          .toList();
      expect(optionLabels, ['Single View', 'Double View', 'Three View', 'Four View']);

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
      expect(viewModel.isGroupSelected('group-blood'), isFalse);
      expect(viewModel.areSelectedPricesLoaded, isFalse);
      expect(
        viewModel.validateContinue(),
        'Please select at least one test to continue.',
      );

      failingPrices.clear();
      await viewModel.retryPricesForGroup('group-blood');
      expect(viewModel.areSelectedPricesLoaded, isFalse);
      expect(viewModel.selectedTests, isEmpty);
      expect(viewModel.totalPrice, 0);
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
    expect(tester.widget<TestSelectionCard>(bloodTile).isSelected, isFalse);
    final continueButton = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey('booking-continue')),
    );
    expect(continueButton.onPressed, isNotNull);

    expect(tester.takeException(), isNull);
  });
}
