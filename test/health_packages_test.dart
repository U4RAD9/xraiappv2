import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xraiappv2/api/models/location_item.dart';
import 'package:xraiappv2/api/models/service_group.dart';
import 'package:xraiappv2/api/models/service_item.dart';
import 'package:xraiappv2/api/models/time_slot.dart';
import 'package:xraiappv2/api/package_config.dart';
import 'package:xraiappv2/api/services/catalogue_api_service.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/booking_flow_arguments.dart';
import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/viewmodels/health_packages_view_model.dart';
import 'package:xraiappv2/features/booking/viewmodels/test_selection_view_model.dart';
import 'package:xraiappv2/features/booking/views/pages/health_packages_page.dart';

void main() {
  test(
    'package groups load concurrently, preserve API order, and deduplicate',
    () async {
      final service = _FakeCatalogueApiService(
        servicesByGroup: {
          '1023': const [
            ServiceItem(
              serviceId: 'package-1',
              serviceName: 'Essential Package (CBC, ECG)',
            ),
            ServiceItem(serviceId: 'shared', serviceName: 'Shared service'),
          ],
          '1026': const [
            ServiceItem(serviceId: 'package-2', serviceName: 'Surgery package'),
            ServiceItem(
              serviceId: 'shared',
              serviceName: 'Duplicate should not replace first',
            ),
          ],
        },
      );
      final viewModel = HealthPackagesViewModel(
        catalogueApiService: service,
        initialLocationId: 'loc-1',
      );

      await viewModel.load();

      expect(packageGroupIds, [1023, 1026]);
      expect(service.groupRequests, ['1023', '1026']);
      expect(viewModel.packages.map((entry) => entry.service.serviceId), [
        'package-1',
        'shared',
        'package-2',
      ]);
      expect(
        viewModel.packages[0].service.serviceName,
        'Essential Package (CBC, ECG)',
      );
      expect(viewModel.packages[2].groupName, 'CFS Pre Surgery Check up');
      expect(service.priceRequests, hasLength(3));
      viewModel.dispose();
    },
  );

  test('one failed group is skipped while the other still loads', () async {
    final service = _FakeCatalogueApiService(
      servicesByGroup: {
        '1023': const [
          ServiceItem(serviceId: 'available', serviceName: 'Available'),
        ],
      },
      failedGroups: {'1026'},
    );
    final viewModel = HealthPackagesViewModel(
      catalogueApiService: service,
      initialLocationId: 'loc-1',
    );

    await viewModel.load();

    expect(viewModel.error, isNull);
    expect(viewModel.packages.map((entry) => entry.service.serviceId), [
      'available',
    ]);
    viewModel.dispose();
  });

  test('all failed groups expose a retry error', () async {
    final viewModel = HealthPackagesViewModel(
      catalogueApiService: _FakeCatalogueApiService(
        failedGroups: {'1023', '1026'},
      ),
      initialLocationId: 'loc-1',
    );

    await viewModel.load();

    expect(viewModel.packages, isEmpty);
    expect(viewModel.error, 'Unable to load health packages. Please retry.');
    viewModel.dispose();
  });

  test(
    'successful empty groups produce the empty state, not an error',
    () async {
      final viewModel = HealthPackagesViewModel(
        catalogueApiService: _FakeCatalogueApiService(),
        initialLocationId: 'loc-1',
      );

      await viewModel.load();

      expect(viewModel.error, isNull);
      expect(viewModel.packages, isEmpty);
      viewModel.dispose();
    },
  );

  test('loading remains active until both group requests complete', () async {
    final groupCompleters = {
      '1023': Completer<List<ServiceItem>>(),
      '1026': Completer<List<ServiceItem>>(),
    };
    final viewModel = HealthPackagesViewModel(
      catalogueApiService: _FakeCatalogueApiService(
        groupCompleters: groupCompleters,
      ),
      initialLocationId: 'loc-1',
    );

    final load = viewModel.load();
    expect(viewModel.isLoading, isTrue);
    groupCompleters['1023']!.complete(const []);
    groupCompleters['1026']!.complete(const []);
    await load;

    expect(viewModel.isLoading, isFalse);
    viewModel.dispose();
  });

  test('failed prices cannot be selected or continued', () async {
    final service = _FakeCatalogueApiService(
      servicesByGroup: {
        '1023': const [
          ServiceItem(serviceId: 'unpriced', serviceName: 'Unpriced package'),
        ],
      },
      failedPrices: {'unpriced'},
    );
    final viewModel = HealthPackagesViewModel(
      catalogueApiService: service,
      initialLocationId: 'loc-1',
    );

    await viewModel.load();

    expect(viewModel.isPriceUnavailable('unpriced'), isTrue);
    expect(viewModel.priceFor('unpriced'), isNull);
    viewModel.togglePackage('unpriced');
    expect(viewModel.isSelected('unpriced'), isFalse);
    expect(viewModel.canContinue, isFalse);
    viewModel.dispose();
  });

  test(
    'selection toggles and handoff merges with prior booking tests',
    () async {
      final service = _FakeCatalogueApiService(
        servicesByGroup: {
          '1023': const [
            ServiceItem(
              serviceId: 'package-1',
              serviceName: 'Essential Package (CBC, ECG)',
            ),
          ],
        },
      );
      final packages = HealthPackagesViewModel(
        catalogueApiService: service,
        initialLocationId: 'loc-1',
      );
      await packages.load();
      packages.togglePackage('package-1');

      expect(packages.canContinue, isTrue);
      final existing = const DiagnosticTest(
        id: 'existing-test',
        name: 'Existing test',
        price: 20,
        groupId: 'existing-group',
      );
      final selection = packages.selectedTestsWith([existing]);
      expect(selection, hasLength(2));
      expect(selection.first.id, 'existing-test');
      expect(selection.last.id, 'package-1');
      expect(selection.last.name, 'Essential Package (CBC, ECG)');
      expect(selection.last.groupId, '1023');
      expect(selection.last.price, 125);

      final bookingState = TestSelectionViewModel(
        patient: const Patient(id: 'patient-1', name: 'Patient'),
        catalogueApiService: service,
        initialSelectedTests: selection,
        initialLocationId: 'loc-1',
      );
      await bookingState.loadCatalogue();
      expect(bookingState.selectedTests.map((test) => test.id), [
        'existing-test',
        'package-1',
      ]);
      expect(bookingState.priceFor('package-1'), 125);
      bookingState.dispose();

      packages.togglePackage('package-1');
      expect(packages.isSelected('package-1'), isFalse);
      expect(packages.canContinue, isFalse);
      packages.dispose();
    },
  );

  testWidgets(
    'package cards show Price not available when the price request fails',
    (tester) async {
      final service = _FakeCatalogueApiService(
        servicesByGroup: {
          '1023': const [
            ServiceItem(serviceId: 'unpriced', serviceName: 'Unpriced package'),
          ],
        },
        failedPrices: {'unpriced'},
      );
      await tester.pumpWidget(
        MaterialApp(
          home: HealthPackagesPage(
            catalogueApiService: service,
            initialSelection: const BookingFlowArguments(locationId: 'loc-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Price not available'), findsOneWidget);
      final continueButton = tester.widget<ElevatedButton>(
        find.byKey(const ValueKey('health-packages-continue')),
      );
      expect(continueButton.onPressed, isNull);
    },
  );

  testWidgets('empty catalogue shows the specified empty message', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HealthPackagesPage(
          catalogueApiService: _FakeCatalogueApiService(),
          initialSelection: const BookingFlowArguments(locationId: 'loc-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No health packages available right now'), findsOneWidget);
  });

  testWidgets('long package names wrap on a narrow phone screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 750);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: HealthPackagesPage(
          catalogueApiService: _FakeCatalogueApiService(
            servicesByGroup: {
              '1023': const [
                ServiceItem(
                  serviceId: 'long-package',
                  serviceName:
                      'Pre surgery package 1 (RBS, Urine routine, ECG 12 lead)',
                ),
              ],
            },
          ),
          initialSelection: const BookingFlowArguments(locationId: 'loc-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pre surgery package 1'), findsOneWidget);
    expect(find.text('RBS, Urine routine, ECG 12 lead'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('package titles split bracket descriptions without modifying names', () {
    final ordinary = HealthPackagesViewModel.splitServiceName(
      'Comprehensive Health Screening',
    );
    final bracketed = HealthPackagesViewModel.splitServiceName(
      'Pre surgery package 1 (RBS, Urine routine, ECG 12 lead)',
    );
    final nested = HealthPackagesViewModel.splitServiceName(
      'Package (Blood (CBC), ECG)',
    );
    final empty = HealthPackagesViewModel.splitServiceName('Package ()');

    expect(ordinary.title, 'Comprehensive Health Screening');
    expect(ordinary.secondary, isNull);
    expect(bracketed.title, 'Pre surgery package 1');
    expect(bracketed.secondary, 'RBS, Urine routine, ECG 12 lead');
    expect(nested.secondary, 'Blood (CBC), ECG');
    expect(empty.title, 'Package');
    expect(empty.secondary, isNull);
  });

  test('location resolution matches the selected address city', () async {
    final service = _FakeCatalogueApiService(
      servicesByGroup: {
        '1023': const [
          ServiceItem(serviceId: 'package', serviceName: 'Package'),
        ],
      },
      locations: const [
        LocationItem(
          locationId: 'gurgaon',
          locationName: 'Gurgaon',
          isActive: true,
        ),
      ],
    );
    final viewModel = HealthPackagesViewModel(
      catalogueApiService: service,
      selectedAddress: const BookingAddress(
        id: 'address-1',
        label: 'Home',
        lineOne: '',
        lineTwo: '',
        city: 'Gurugram',
      ),
    );

    await viewModel.load();

    expect(viewModel.selectedLocationId, 'gurgaon');
    expect(viewModel.priceFor('package'), 125);
    viewModel.dispose();
  });
}

class _FakeCatalogueApiService extends CatalogueApiService {
  _FakeCatalogueApiService({
    this._servicesByGroup = const {},
    this._failedGroups = const {},
    this._failedPrices = const {},
    this._groupCompleters = const {},
    this._locations = const [
      LocationItem(
        locationId: 'loc-1',
        locationName: 'Test City',
        isActive: true,
      ),
    ],
  });

  final Map<String, List<ServiceItem>> _servicesByGroup;
  final Set<String> _failedGroups;
  final Set<String> _failedPrices;
  final Map<String, Completer<List<ServiceItem>>> _groupCompleters;
  final List<LocationItem> _locations;
  final groupRequests = <String>[];
  final priceRequests = <String>[];

  @override
  Future<List<ServiceItem>> getServicesByGroup(String groupId) async {
    groupRequests.add(groupId);
    if (_failedGroups.contains(groupId)) throw StateError('group failure');
    final completer = _groupCompleters[groupId];
    if (completer != null) return completer.future;
    return _servicesByGroup[groupId] ?? const [];
  }

  @override
  Future<List<ServiceGroup>> getServiceGroups() async => const [
    ServiceGroup(
      serviceGroupId: '1023',
      serviceGroupName: 'HEALTH CHECK UP',
      isActive: true,
    ),
    ServiceGroup(
      serviceGroupId: '1026',
      serviceGroupName: 'CFS Pre Surgery Check up',
      isActive: true,
    ),
  ];

  @override
  Future<List<LocationItem>> getLocations() async => _locations;

  @override
  Future<num> getPrice({
    required String locationId,
    required String serviceId,
    required String groupId,
  }) async {
    priceRequests.add('$locationId:$groupId:$serviceId');
    if (_failedPrices.contains(serviceId)) throw StateError('price failure');
    return serviceId == 'package-1' ||
            serviceId == 'package' ||
            serviceId == 'long-package'
        ? 125
        : 75;
  }

  @override
  Future<List<TimeSlot>> getSlots(DateTime date) async => const [];
}
