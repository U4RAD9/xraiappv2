import 'package:flutter/foundation.dart';
import 'package:xraiappv2/api/models/location_item.dart';
import 'package:xraiappv2/api/models/service_group.dart';
import 'package:xraiappv2/api/models/service_item.dart';
import 'package:xraiappv2/api/package_config.dart';
import 'package:xraiappv2/api/services/catalogue_api_service.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/viewmodels/test_selection_view_model.dart';

class HealthPackageEntry {
  const HealthPackageEntry({
    required this.service,
    required this.groupId,
    required this.groupName,
  });

  final ServiceItem service;
  final String groupId;
  final String groupName;
}

class ServiceNameParts {
  const ServiceNameParts({required this.title, this.secondary});

  final String title;
  final String? secondary;
}

class HealthPackagesViewModel extends ChangeNotifier {
  HealthPackagesViewModel({
    CatalogueApiService? catalogueApiService,
    this._selectedAddress,
    this._initialSelectedTests = const [],
    String? initialLocationId,
  }) : _catalogueApiService = catalogueApiService ?? CatalogueApiService(),
       _selectedLocationId = initialLocationId;

  final CatalogueApiService _catalogueApiService;
  final BookingAddress? _selectedAddress;
  final List<DiagnosticTest> _initialSelectedTests;
  List<HealthPackageEntry> _packages = const [];
  List<LocationItem> _locations = const [];
  Map<String, String> _groupNames = const {};
  final Map<String, Map<String, num>> _pricesByLocation = {};
  final Set<String> _loadingPriceKeys = {};
  final Set<String> _failedPriceKeys = {};
  final Set<String> _selectedServiceIds = {};
  String? _selectedLocationId;
  String? _error;
  String? _locationError;
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isDisposed = false;

  List<HealthPackageEntry> get packages => List.unmodifiable(_packages);
  List<LocationItem> get locations => List.unmodifiable(_locations);
  String? get selectedLocationId => _selectedLocationId;
  String? get selectedLocationName {
    final id = _selectedLocationId;
    if (id == null) return null;
    for (final location in _locations) {
      if (location.locationId == id) return location.locationName;
    }
    return null;
  }

  String? get error => _error;
  String? get locationError => _locationError;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  bool get requiresLocationSelection =>
      _locations.isNotEmpty && _selectedLocationId == null;
  bool get hasSelectedPackages => _selectedServiceIds.isNotEmpty;
  bool get canContinue =>
      _selectedLocationId != null &&
      _selectedServiceIds.isNotEmpty &&
      _selectedServiceIds.every((id) => priceFor(id) != null);

  num? priceFor(String serviceId) {
    final locationId = _selectedLocationId;
    if (locationId == null) return null;
    return _pricesByLocation[locationId]?[serviceId];
  }

  bool isPriceLoading(String serviceId) {
    final locationId = _selectedLocationId;
    return locationId != null &&
        _loadingPriceKeys.contains(_priceKey(locationId, serviceId));
  }

  bool isPriceUnavailable(String serviceId) {
    final locationId = _selectedLocationId;
    return locationId != null &&
        _failedPriceKeys.contains(_priceKey(locationId, serviceId));
  }

  bool isSelected(String serviceId) => _selectedServiceIds.contains(serviceId);

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final previousLocationId = _selectedLocationId;
      final requests = Future.wait(
        packageGroupIds.map(_loadGroup),
        eagerError: false,
      );
      final locationsRequest = _loadLocations();
      final groupNamesRequest = _loadGroupNames();
      final groupResults = await requests;
      final succeeded = groupResults.where((result) => result.succeeded).length;
      if (succeeded == 0) {
        _packages = const [];
        _selectedServiceIds.clear();
        _error = 'Unable to load health packages. Please retry.';
        return;
      }

      _locations = await locationsRequest;
      _groupNames = await groupNamesRequest;
      _packages = _mergePackages(groupResults);
      _selectedServiceIds
        ..retainAll(_packages.map((item) => item.service.serviceId))
        ..addAll(
          _initialSelectedTests
              .map((test) => test.id)
              .where(
                (serviceId) => _packages.any(
                  (item) => item.service.serviceId == serviceId,
                ),
              ),
        );

      final validPreviousLocation = _locations.any(
        (location) => location.locationId == previousLocationId,
      );
      if (validPreviousLocation) {
        _selectedLocationId = previousLocationId;
      } else {
        _selectedLocationId = TestSelectionViewModel.matchLocationForAddress(
          _selectedAddress,
          _locations,
        )?.locationId;
      }
      final locationId = _selectedLocationId;
      if (locationId != null) await _loadPricesForLocation(locationId);
      _hasLoaded = true;
    } on Exception {
      _error = 'Unable to load health packages. Please retry.';
      _packages = const [];
    } finally {
      _isLoading = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  Future<List<LocationItem>> _loadLocations() async {
    try {
      _locationError = null;
      final locations = await _catalogueApiService.getLocations();
      if (locations.isEmpty) {
        _locationError = 'No service locations are available.';
      }
      return locations;
    } on Object {
      _locationError = 'Service locations are unavailable.';
      return const [];
    }
  }

  Future<Map<String, String>> _loadGroupNames() async {
    try {
      final groups = await _catalogueApiService.getServiceGroups();
      return {
        for (final ServiceGroup group in groups)
          group.serviceGroupId: group.serviceGroupName,
      };
    } on Object {
      return const {};
    }
  }

  Future<_PackageGroupResult> _loadGroup(int id) async {
    try {
      return _PackageGroupResult(
        groupId: id.toString(),
        services: await _catalogueApiService.getServicesByGroup(id.toString()),
      );
    } on Object {
      return _PackageGroupResult(groupId: id.toString(), succeeded: false);
    }
  }

  List<HealthPackageEntry> _mergePackages(
    List<_PackageGroupResult> groupResults,
  ) {
    final seenServiceIds = <String>{};
    final packages = <HealthPackageEntry>[];
    for (final result in groupResults) {
      if (!result.succeeded) continue;
      for (final service in result.services) {
        if (!seenServiceIds.add(service.serviceId)) continue;
        packages.add(
          HealthPackageEntry(
            service: service,
            groupId: result.groupId,
            groupName: _groupNames[result.groupId] ?? 'Group ${result.groupId}',
          ),
        );
      }
    }
    return packages;
  }

  Future<void> selectLocation(LocationItem location) async {
    if (!_locations.any(
      (candidate) => candidate.locationId == location.locationId,
    )) {
      return;
    }
    _selectedLocationId = location.locationId;
    notifyListeners();
    await _loadPricesForLocation(location.locationId);
  }

  Future<void> _loadPricesForLocation(String locationId) async {
    final prices = _pricesByLocation.putIfAbsent(locationId, () => {});
    final packageEntries = _packages
        .where((entry) => !prices.containsKey(entry.service.serviceId))
        .toList(growable: false);
    if (packageEntries.isEmpty) return;
    for (final entry in packageEntries) {
      _loadingPriceKeys.add(_priceKey(locationId, entry.service.serviceId));
      _failedPriceKeys.remove(_priceKey(locationId, entry.service.serviceId));
    }
    notifyListeners();
    await Future.wait(
      packageEntries.map((entry) async {
        final key = _priceKey(locationId, entry.service.serviceId);
        try {
          prices[entry.service.serviceId] = await _catalogueApiService.getPrice(
            locationId: locationId,
            serviceId: entry.service.serviceId,
            groupId: entry.groupId,
          );
        } on Object {
          _failedPriceKeys.add(key);
        } finally {
          _loadingPriceKeys.remove(key);
        }
      }),
    );
    if (!_isDisposed) notifyListeners();
  }

  Future<void> retryPrices() async {
    final locationId = _selectedLocationId;
    if (locationId == null) return;
    final failedKeys = _failedPriceKeys
        .where((key) => key.startsWith('$locationId::'))
        .toList(growable: false);
    for (final key in failedKeys) {
      final serviceId = key.substring(key.indexOf('::') + 2);
      _pricesByLocation[locationId]?.remove(serviceId);
      _failedPriceKeys.remove(key);
    }
    await _loadPricesForLocation(locationId);
  }

  void togglePackage(String serviceId) {
    if (_selectedServiceIds.contains(serviceId)) {
      _selectedServiceIds.remove(serviceId);
      notifyListeners();
      return;
    }
    if (priceFor(serviceId) == null) return;
    _selectedServiceIds.add(serviceId);
    notifyListeners();
  }

  List<DiagnosticTest> selectedTestsWith(
    Iterable<DiagnosticTest> existingTests,
  ) {
    final merged = <String, DiagnosticTest>{
      for (final test in existingTests) test.id: test,
    };
    for (final entry in _packages) {
      final serviceId = entry.service.serviceId;
      if (!_selectedServiceIds.contains(serviceId)) continue;
      final price = priceFor(serviceId);
      if (price == null) continue;
      merged.putIfAbsent(
        serviceId,
        () => DiagnosticTest(
          id: serviceId,
          name: entry.service.serviceName,
          price: price,
          groupId: entry.groupId,
        ),
      );
    }
    return List.unmodifiable(merged.values);
  }

  static ServiceNameParts splitServiceName(String serviceName) {
    final openIndex = serviceName.indexOf('(');
    if (openIndex < 0) {
      return ServiceNameParts(title: serviceName.trim());
    }
    final title = serviceName.substring(0, openIndex).trim();
    var depth = 0;
    var closeIndex = -1;
    for (var index = openIndex; index < serviceName.length; index++) {
      if (serviceName[index] == '(') depth++;
      if (serviceName[index] == ')') {
        depth--;
        if (depth == 0) {
          closeIndex = index;
          break;
        }
      }
    }
    final end = closeIndex < 0 ? serviceName.length : closeIndex;
    final secondary = serviceName.substring(openIndex + 1, end).trim();
    return ServiceNameParts(
      title: title.isEmpty ? serviceName.trim() : title,
      secondary: secondary.isEmpty ? null : secondary,
    );
  }

  static String _priceKey(String locationId, String serviceId) =>
      '$locationId::$serviceId';

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

class _PackageGroupResult {
  const _PackageGroupResult({
    required this.groupId,
    this.services = const [],
    this.succeeded = true,
  });

  final String groupId;
  final List<ServiceItem> services;
  final bool succeeded;
}
