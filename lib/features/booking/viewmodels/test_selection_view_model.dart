import 'package:flutter/foundation.dart';
import 'package:xraiappv2/api/models/location_item.dart';
import 'package:xraiappv2/api/models/service_group.dart';
import 'package:xraiappv2/api/models/service_item.dart';
import 'package:xraiappv2/api/models/time_slot.dart';
import 'package:xraiappv2/api/services/catalogue_api_service.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/coupon.dart';
import 'package:xraiappv2/features/booking/models/diagnostic_test.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/models/xray_view.dart';
import 'package:xraiappv2/features/booking/repositories/coupon_validation_repository.dart';

class TestSelectionViewModel extends ChangeNotifier {
  static const chestXRayTestId = 'chest-x-ray';
  static const ecgTestId = 'ecg-12-lead';

  TestSelectionViewModel({
    required this.patient,
    CouponValidationRepository? couponRepository,
    CatalogueApiService? catalogueApiService,
    this._initialSelectedTests = const [],
    String? initialLocationId,
    BookingAddress? initialAddress,
  }) : _couponRepository =
           couponRepository ?? const UnavailableCouponValidationRepository(),
       _catalogueApiService = catalogueApiService ?? CatalogueApiService() {
    final address = patient.homeAddress?.trim();
    if (initialAddress == null && address != null && address.isNotEmpty) {
      final savedAddress = BookingAddress(
        id: 'patient-address-${patient.id}',
        label: 'Home',
        lineOne: address,
        lineTwo: patient.pinCode ?? '',
        pinCode: patient.pinCode ?? '',
      );
      _savedAddresses.add(savedAddress);
      _selectedAddressId = savedAddress.id;
    }
    if (initialLocationId != null && initialLocationId.isNotEmpty) {
      _selectedLocationId = initialLocationId;
      _hasSessionLocationChoice = true;
    }
    if (initialAddress != null) {
      _savedAddresses.add(initialAddress);
      _selectedAddressId = initialAddress.id;
    }
  }

  static int _nextAddressId = 0;

  final Patient patient;
  final CouponValidationRepository _couponRepository;
  final CatalogueApiService _catalogueApiService;
  final List<DiagnosticTest> _initialSelectedTests;
  final Set<String> _selectedTestIds = {};
  final Map<String, ServiceItem> _servicesById = {};
  final Map<String, String> _serviceGroupsById = {};
  final Map<String, List<ServiceItem>> _servicesByGroup = {};
  final Map<String, num> _servicePrices = {};
  final Map<String, Map<String, num>> _pricesByLocation = {};
  final Set<String> _loadingPriceKeys = {};
  final Set<String> _failedPriceIds = {};
  final Set<String> _selectedGroupOnlyIds = {};
  final Map<String, num> _groupOnlyPrices = {};
  final Set<String> _failedGroupOnlyPriceIds = {};
  final Set<String> _loadingGroupOnlyPriceKeys = {};
  final Set<String> _loadingServiceGroupIds = {};
  final Set<String> _loadedServiceGroupIds = {};
  final List<BookingAddress> _savedAddresses = [];
  List<ServiceGroup> _serviceGroups = const [];
  List<LocationItem> _locations = const [];
  List<ServiceItem> _services = const [];
  List<TimeSlot> _timeSlots = const [];
  String? _selectedGroupId;
  String? _selectedLocationId;
  String? _selectedAddressId;
  VisitLocation _selectedVisitLocation = VisitLocation.homeVisit;
  String _selectedTimeSlot = '';
  String? _selectedTimeSlotId;
  TimeSlot? _pendingTimeSlot;
  DateTime _selectedDate = DateTime.now();
  bool _isLoadingCatalogue = false;
  bool _isLoadingServices = false;
  bool _isLoadingSlots = false;
  String? _catalogueError;
  String? _slotError;
  bool _hasSessionLocationChoice = false;
  bool _isDisposed = false;
  PrescriptionAttachment? _prescription;
  PaymentMode? _paymentMode;
  Set<XRayView> _selectedXRayViews = {};
  Set<XRayView>? _lastConfirmedXRayViews;
  Set<XRayView>? _pendingXRayViews;
  String _couponCode = '';
  CouponValidationResult? _appliedCoupon;
  bool _isValidatingCoupon = false;
  int _selectionVersion = 0;

  List<ServiceGroup> get serviceGroups => List.unmodifiable(_serviceGroups);

  List<LocationItem> get locations => List.unmodifiable(_locations);

  List<ServiceItem> get services => List.unmodifiable(_services);

  List<TimeSlot> get timeSlots => List.unmodifiable(_timeSlots);

  bool get isLoadingCatalogue => _isLoadingCatalogue;

  bool get isLoadingServices => _isLoadingServices;

  bool isLoadingServicesForGroup(String groupId) =>
      _loadingServiceGroupIds.contains(groupId);

  bool isServiceGroupLoaded(String groupId) =>
      _loadedServiceGroupIds.contains(groupId);

  Set<String> get selectedGroupOnlyIds =>
      Set.unmodifiable(_selectedGroupOnlyIds);

  bool get isLoadingSlots => _isLoadingSlots;

  String? get catalogueError => _catalogueError;

  String? get slotError => _slotError;

  String? get selectedGroupId => _selectedGroupId;

  String? get selectedLocationId => _selectedLocationId;

  VisitLocation get selectedVisitLocation => _selectedVisitLocation;

  bool get requiresLocationSelection =>
      _locations.isNotEmpty && _selectedLocationId == null;

  DateTime get selectedDate => _selectedDate;

  List<BookingAddress> get savedAddresses => List.unmodifiable(_savedAddresses);

  bool isLoadingPrice(String serviceId) {
    final locationId = _selectedLocationId;
    return locationId != null &&
        _loadingPriceKeys.contains(_priceKey(locationId, serviceId));
  }

  num? priceFor(String serviceId) => _servicePrices[serviceId];

  bool isPriceUnavailable(String serviceId) =>
      _failedPriceIds.contains(serviceId);

  bool canSelectService(String serviceId) =>
      !_failedPriceIds.contains(serviceId) &&
      (_selectedLocationId == null ||
          isLoadingPrice(serviceId) ||
          _servicePrices.containsKey(serviceId));

  List<ServiceItem> servicesForGroup(String groupId) =>
      List.unmodifiable(_servicesByGroup[groupId] ?? const <ServiceItem>[]);

  bool isGroupSelected(String groupId) =>
      selectedServiceIdsForGroup(groupId).isNotEmpty ||
      _selectedGroupOnlyIds.contains(groupId);

  Set<String> selectedServiceIdsForGroup(String groupId) => Set.unmodifiable(
    _selectedTestIds.where(
      (serviceId) => _serviceGroupsById[serviceId] == groupId,
    ),
  );

  String? selectedServiceIdForGroup(String groupId) {
    final serviceIds = selectedServiceIdsForGroup(groupId);
    return serviceIds.isEmpty ? null : serviceIds.first;
  }

  num? priceForGroup(String groupId) {
    if (_selectedGroupOnlyIds.contains(groupId)) {
      return _groupOnlyPrices[groupId];
    }
    final services = _servicesByGroup[groupId] ?? const <ServiceItem>[];
    final serviceIds = services.length == 1
        ? {services.single.serviceId}
        : selectedServiceIdsForGroup(groupId);
    if (serviceIds.isEmpty ||
        serviceIds.any((serviceId) => !_servicePrices.containsKey(serviceId))) {
      return null;
    }
    return serviceIds.fold<num>(
      0,
      (total, serviceId) => total + _servicePrices[serviceId]!,
    );
  }

  bool isGroupPriceLoading(String groupId) {
    if (_selectedGroupOnlyIds.contains(groupId)) {
      return _loadingGroupOnlyPriceKeys.contains(groupId);
    }
    final services = _servicesByGroup[groupId] ?? const <ServiceItem>[];
    final serviceIds = services.length == 1
        ? {services.single.serviceId}
        : selectedServiceIdsForGroup(groupId);
    return serviceIds.any(isLoadingPrice);
  }

  bool isGroupPriceFailed(String groupId) {
    if (_selectedGroupOnlyIds.contains(groupId)) {
      return _failedGroupOnlyPriceIds.contains(groupId);
    }
    final services = _servicesByGroup[groupId] ?? const <ServiceItem>[];
    final serviceIds = services.length == 1
        ? {services.single.serviceId}
        : selectedServiceIdsForGroup(groupId);
    return serviceIds.any(_failedPriceIds.contains);
  }

  Future<void> retryPricesForGroup(String groupId) async {
    final locationId = _selectedLocationId;
    if (locationId == null) return;
    if (_selectedGroupOnlyIds.contains(groupId)) {
      await _fetchGroupOnlyPrice(groupId, locationId);
      return;
    }
    final services = _servicesByGroup[groupId] ?? const <ServiceItem>[];
    final serviceIds = services.length == 1
        ? {services.single.serviceId}
        : selectedServiceIdsForGroup(groupId);
    await Future.wait(
      serviceIds
          .where(_failedPriceIds.contains)
          .map((serviceId) => _fetchPrice(serviceId, locationId)),
    );
  }

  Future<void> retryCatalogue() async {
    final locationId = _selectedLocationId;
    if (locationId != null && _failedPriceIds.isNotEmpty) {
      final failedIds = _failedPriceIds.toList();
      await Future.wait(
        failedIds.map((serviceId) => _fetchPrice(serviceId, locationId)),
      );
      return;
    }
    await loadCatalogue();
  }

  bool get isAddressSelected => selectedAddress != null;

  BookingAddress? get selectedAddress {
    final selectedId = _selectedAddressId;
    if (selectedId == null) return null;
    for (final address in _savedAddresses) {
      if (address.id == selectedId) return address;
    }
    return null;
  }

  BookingAddress? get homeAddress =>
      selectedAddress ??
      (_savedAddresses.isEmpty ? null : _savedAddresses.first);

  String get selectedTimeSlot => _selectedTimeSlot;

  String? get pendingTimeSlot => _pendingTimeSlot?.slotName;

  bool get canConfirmTimeSlotSelection => _pendingTimeSlot != null;

  PrescriptionAttachment? get prescription => _prescription;

  PaymentMode? get paymentMode => _paymentMode;

  String get couponCode => _couponCode;

  CouponValidationResult? get appliedCoupon =>
      _isCouponCurrent ? _appliedCoupon : null;

  bool get hasAppliedCoupon => _isCouponCurrent;

  bool get isValidatingCoupon => _isValidatingCoupon;

  num get originalTotalPrice =>
      selectedTests.fold(0, (total, test) => total + test.price);

  bool get areSelectedPricesLoaded =>
      _selectedTestIds.isNotEmpty &&
      _selectedTestIds.every(_servicePrices.containsKey) &&
      _selectedGroupOnlyIds.every(_groupOnlyPrices.containsKey);

  bool get hasUnpricedSelectedTests =>
      _selectedTestIds.isNotEmpty && !areSelectedPricesLoaded;

  int get couponDiscount =>
      _isCouponCurrent ? _appliedCoupon!.discountAmount : 0;

  Set<XRayView> get selectedXRayViews => Set.unmodifiable(_selectedXRayViews);

  Set<XRayView> get pendingXRayViews =>
      Set.unmodifiable(_pendingXRayViews ?? const <XRayView>{});

  bool get canConfirmXRayViewSelection =>
      _pendingXRayViews?.isNotEmpty ?? false;

  bool get canPayNow => canContinue && _paymentMode != null;

  List<DiagnosticTest> get selectedTests => List.unmodifiable(
    [
      for (final id in _selectedTestIds)
        if (_servicesById.containsKey(id) &&
            _servicePrices.containsKey(id))
          DiagnosticTest(
            id: id,
            name: _servicesById[id]!.serviceName,
            price: _servicePrices[id]!,
            groupId: _serviceGroupsById[id],
          ),
      for (final groupId in _selectedGroupOnlyIds)
        if (_groupOnlyPrices.containsKey(groupId))
          DiagnosticTest(
            id: '',
            name: _serviceGroupName(groupId),
            price: _groupOnlyPrices[groupId]!,
            groupId: groupId,
            isGroupOnly: true,
          ),
    ]
  );

  String _serviceGroupName(String groupId) =>
      _serviceGroups
          .firstWhere(
            (group) => group.serviceGroupId == groupId,
            orElse: () => ServiceGroup(
              serviceGroupId: groupId,
              serviceGroupName: groupId,
              isActive: true,
            ),
          )
          .serviceGroupName;

  List<DiagnosticTest> get currentTests => _services
      .map(
        (service) => DiagnosticTest(
          id: service.serviceId,
          name: service.serviceName,
          price: _servicePrices[service.serviceId] ?? 0,
          groupId: _serviceGroupsById[service.serviceId],
        ),
      )
      .toList(growable: false);

  num get totalPrice =>
      (originalTotalPrice - couponDiscount).clamp(0, originalTotalPrice);

  bool get canConfirmBooking =>
      _selectedTestIds.isNotEmpty &&
      areSelectedPricesLoaded &&
      isAddressSelected &&
      _selectedLocationId != null &&
      _selectedTimeSlotId != null;

  bool get canContinue => canConfirmBooking && _paymentMode != null;

  String? validateContinue() => _validationError(requirePaymentMethod: true);

  String? validatePayNow() => _validationError(requirePaymentMethod: true);

  String? validateCashOnDelivery() {
    selectPaymentMode(PaymentMode.cashOnDelivery);
    return _validationError(requirePaymentMethod: false);
  }

  String? _validationError({required bool requirePaymentMethod}) {
    if (_selectedTestIds.isEmpty) {
      return 'Please select at least one test to continue.';
    }
    if (_selectedLocationId == null) {
      return 'Please select a location to continue.';
    }
    if (!areSelectedPricesLoaded) {
      return 'Please wait for selected test prices to load.';
    }
    if (!isAddressSelected) {
      return 'Please select or add a home address to continue.';
    }
    if (requirePaymentMethod && _paymentMode == null) {
      return 'Please select a payment method to continue.';
    }
    if (_selectedTimeSlotId == null) {
      return 'Please select a time slot to continue.';
    }
    return null;
  }

  Future<void> loadCatalogue() async {
    if (_isLoadingCatalogue) return;
    _isLoadingCatalogue = true;
    _catalogueError = null;
    notifyListeners();
    try {
      final groupsRequest = _catalogueApiService.getServiceGroups();
      final locationsRequest = _catalogueApiService.getLocations();
      _serviceGroups = await groupsRequest;
      _locations = await locationsRequest;
      if (_selectedGroupId == null && _serviceGroups.isNotEmpty) {
        _selectedGroupId = _serviceGroups.first.serviceGroupId;
      }
      await _loadServicesForAllGroups();
      _addInitialSelectedTests();
      if (_selectedLocationId != null &&
          !_locations.any(
            (location) => location.locationId == _selectedLocationId,
          )) {
        _selectedLocationId = null;
        _hasSessionLocationChoice = false;
      }
      if (_hasSessionLocationChoice && _selectedLocationId != null) {
        await _setServiceLocation(_selectedLocationId!);
      } else {
        await resolveLocationForSelectedAddress();
      }
      await loadSlots(_selectedDate);
    } on Exception {
      if (!_isDisposed) _catalogueError = 'Unable to load tests and locations.';
    } finally {
      if (!_isDisposed) {
        _isLoadingCatalogue = false;
        notifyListeners();
      }
    }
  }

  Future<void> selectGroup(String groupId) async {
    if (!_serviceGroups.any((group) => group.serviceGroupId == groupId)) return;
    _selectedGroupId = groupId;
    _services = _servicesByGroup[groupId] ?? const [];
    notifyListeners();
  }

  Future<List<ServiceItem>> ensureServicesForGroup(String groupId) async {
    if (_loadedServiceGroupIds.contains(groupId)) {
      return List.unmodifiable(_servicesByGroup[groupId] ?? const []);
    }
    if (_loadingServiceGroupIds.contains(groupId)) {
      return List.unmodifiable(_servicesByGroup[groupId] ?? const []);
    }

    _loadingServiceGroupIds.add(groupId);
    notifyListeners();
    try {
      final services = await _catalogueApiService.getServicesByGroup(groupId);
      if (_isDisposed) return const [];
      _servicesByGroup[groupId] = services;
      _loadedServiceGroupIds.add(groupId);
      for (final service in services) {
        _servicesById[service.serviceId] = service;
        _serviceGroupsById[service.serviceId] = groupId;
      }
      if (_selectedLocationId != null) {
        await Future.wait(
          services.map(
            (service) =>
                _fetchPrice(service.serviceId, _selectedLocationId!),
          ),
        );
      }
      return List.unmodifiable(services);
    } on Exception {
      return const [];
    } finally {
      if (!_isDisposed) {
        _loadingServiceGroupIds.remove(groupId);
        notifyListeners();
      }
    }
  }

  Future<void> toggleGroupOnlyService(String groupId) async {
    if (!_serviceGroups.any((group) => group.serviceGroupId == groupId)) return;
    if (_selectedGroupOnlyIds.remove(groupId)) {
      _groupOnlyPrices.remove(groupId);
      _failedGroupOnlyPriceIds.remove(groupId);
      _selectionVersion++;
      _removeAppliedCoupon();
      notifyListeners();
      return;
    }
    _selectedGroupOnlyIds.add(groupId);
    _selectionVersion++;
    _removeAppliedCoupon();
    notifyListeners();
    final locationId = _selectedLocationId;
    if (locationId != null) {
      await _fetchGroupOnlyPrice(groupId, locationId);
    }
  }

  Future<void> _fetchGroupOnlyPrice(String groupId, String locationId) async {
    if (_groupOnlyPrices.containsKey(groupId)) return;
    if (_loadingGroupOnlyPriceKeys.contains(groupId)) return;
    _loadingGroupOnlyPriceKeys.add(groupId);
    _failedGroupOnlyPriceIds.remove(groupId);
    notifyListeners();
    try {
      final price = await _catalogueApiService.getPrice(
        locationId: locationId,
        groupId: groupId,
      );
      if (_isDisposed) return;
      _groupOnlyPrices[groupId] = price;
      _selectionVersion++;
      _removeAppliedCoupon();
    } on Exception {
      if (!_isDisposed) {
        _failedGroupOnlyPriceIds.add(groupId);
      }
    } finally {
      if (!_isDisposed) {
        _loadingGroupOnlyPriceKeys.remove(groupId);
        notifyListeners();
      }
    }
  }

  Future<void> selectLocation(LocationItem location) async {
    if (!_locations.any((item) => item.locationId == location.locationId)) {
      return;
    }
    _hasSessionLocationChoice = true;
    await _setServiceLocation(location.locationId);
  }

  Future<bool> resolveLocationForSelectedAddress() async {
    if (_hasSessionLocationChoice && _selectedLocationId != null) return true;
    final matchedLocation = _matchLocationForAddress();
    if (matchedLocation == null) {
      if (_selectedLocationId != null) {
        _selectedLocationId = null;
        _servicePrices.clear();
        _removeAppliedCoupon();
        notifyListeners();
      }
      return false;
    }
    await _setServiceLocation(matchedLocation.locationId);
    return true;
  }

  void selectVisitLocation(VisitLocation location) {
    if (_selectedVisitLocation == location) return;
    _selectedVisitLocation = location;
    notifyListeners();
  }

  Future<void> toggleTest(String testId) async {
    if (!_servicesById.containsKey(testId)) return;
    if (_failedPriceIds.contains(testId)) return;
    if (_selectedTestIds.remove(testId)) {
      _selectionVersion++;
      _removeAppliedCoupon();
      notifyListeners();
      return;
    }
    final locationId = _selectedLocationId;
    if (_selectedTestIds.add(testId)) {
      _selectionVersion++;
      _removeAppliedCoupon();
      notifyListeners();
    }
    if (locationId != null && !_servicePrices.containsKey(testId)) {
      await _fetchPrice(testId, locationId);
    }
  }

  Future<void> selectServiceForGroup(String groupId, String serviceId) async {
    if (_serviceGroupsById[serviceId] != groupId) return;
    await toggleTest(serviceId);
  }

  Future<void> setSelectedServicesForGroup(
    String groupId,
    Set<String> selectedServiceIds,
  ) async {
    final validSelection = selectedServiceIds
        .where((serviceId) => _serviceGroupsById[serviceId] == groupId)
        .toSet();
    final currentSelection = selectedServiceIdsForGroup(groupId);
    final removed = currentSelection.difference(validSelection);
    final added = validSelection.difference(currentSelection);
    if (removed.isEmpty && added.isEmpty) return;

    _selectedTestIds.removeAll(removed);
    _selectedTestIds.addAll(added);
    _failedPriceIds.removeAll(removed);
    _selectionVersion++;
    _removeAppliedCoupon();
    notifyListeners();

    final locationId = _selectedLocationId;
    if (locationId == null) return;
    await Future.wait(
      validSelection
          .where((serviceId) => !_servicePrices.containsKey(serviceId))
          .map((serviceId) => _fetchPrice(serviceId, locationId)),
    );
  }

  Future<void> _loadServicesForAllGroups() async {
    _isLoadingServices = true;
    notifyListeners();
    try {
      final serviceLists = await Future.wait(
        _serviceGroups.map(
          (group) =>
              _catalogueApiService.getServicesByGroup(group.serviceGroupId),
        ),
      );
      if (_isDisposed) return;
      _servicesByGroup.clear();
      _servicesById.clear();
      _serviceGroupsById.clear();
      for (var index = 0; index < _serviceGroups.length; index++) {
        final group = _serviceGroups[index];
        final returnedServices = serviceLists[index];
        final services = returnedServices;
        _servicesByGroup[group.serviceGroupId] = services;
        _loadedServiceGroupIds.add(group.serviceGroupId);
        for (final service in services) {
          _servicesById[service.serviceId] = service;
          _serviceGroupsById[service.serviceId] = group.serviceGroupId;
        }
      }
      _services = _selectedGroupId == null
          ? const []
          : _servicesByGroup[_selectedGroupId] ?? const [];
    } on Exception {
      if (!_isDisposed) {
        _catalogueError = 'Unable to load tests for this category.';
      }
      rethrow;
    } finally {
      if (!_isDisposed) {
        _isLoadingServices = false;
        notifyListeners();
      }
    }
  }

  Future<void> _setServiceLocation(String locationId) async {
    if (_selectedLocationId == locationId) {
      final cachedPrices = _pricesByLocation[locationId];
      if (cachedPrices != null &&
          _servicePrices.length == cachedPrices.length &&
          _failedPriceIds.isEmpty) {
        return;
      }
    }
    _selectedLocationId = locationId;
    _servicePrices
      ..clear()
      ..addAll(_pricesByLocation[locationId] ?? const <String, num>{});
    _groupOnlyPrices.clear();
    _failedGroupOnlyPriceIds.clear();
    _catalogueError = null;
    _removeAppliedCoupon();
    notifyListeners();
    final serviceIds = _servicesById.keys.toList(growable: false);
    await Future.wait(
      serviceIds.map((serviceId) => _fetchPrice(serviceId, locationId)),
    );
    await Future.wait(
      _selectedGroupOnlyIds.map(
        (groupId) => _fetchGroupOnlyPrice(groupId, locationId),
      ),
    );
  }

  LocationItem? _matchLocationForAddress() {
    return matchLocationForAddress(selectedAddress ?? homeAddress, _locations);
  }

  static LocationItem? matchLocationForAddress(
    BookingAddress? address,
    Iterable<LocationItem> locations,
  ) {
    if (address == null) return null;
    final city = _normalizeLocationText(address.city);
    final addressText = _normalizeLocationText(
      '${address.city} ${address.area} ${address.lineOne} '
      '${address.lineTwo} ${address.pinCode}',
    );
    if (addressText.isEmpty) return null;
    final pinCodes = <String>{
      if (address.pinCode.replaceAll(RegExp(r'\D'), '').length >= 5)
        address.pinCode.replaceAll(RegExp(r'\D'), ''),
      for (final match in RegExp(r'\b\d{5,6}\b').allMatches(addressText))
        match.group(0)!,
    };
    for (final location in locations) {
      final locationName = _normalizeLocationText(location.locationName);
      if (locationName.isEmpty) continue;
      final numericLocationName = location.locationName.replaceAll(
        RegExp(r'\D'),
        '',
      );
      if (pinCodes.any(numericLocationName.contains)) {
        return location;
      }
      if (city.isNotEmpty &&
          (locationName.contains(city) || city.contains(locationName))) {
        return location;
      }
      final locationCity = locationName
          .split(' ')
          .firstWhere(
            (part) => RegExp(r'[a-z]').hasMatch(part),
            orElse: () => '',
          );
      if (locationCity.length >= 3 && addressText.contains(locationCity)) {
        return location;
      }
      if (addressText.contains(locationName)) {
        return location;
      }
    }
    return null;
  }

  void _addInitialSelectedTests() {
    for (final test in _initialSelectedTests) {
      _servicesById[test.id] = ServiceItem(
        serviceId: test.id,
        serviceName: test.name,
      );
      final groupId = test.groupId;
      if (groupId != null) {
        _serviceGroupsById[test.id] = groupId;
        final services = _servicesByGroup.putIfAbsent(groupId, () => []);
        if (!services.any((service) => service.serviceId == test.id)) {
          services.add(_servicesById[test.id]!);
        }
      }
      _selectedTestIds.add(test.id);
    }
  }

  static String _normalizeLocationText(String value) => value
      .toLowerCase()
      .replaceAll('gurugram', 'gurgaon')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();

  static String _priceKey(String locationId, String serviceId) =>
      '$locationId::$serviceId';

  void beginXRayViewSelection() {
    _pendingXRayViews = Set.of(
      _selectedXRayViews.isNotEmpty
          ? _selectedXRayViews
          : _lastConfirmedXRayViews ?? {XRayView.doubleView},
    );
    notifyListeners();
  }

  void toggleXRayViewSelection(XRayView xRayView) {
    final pending = _pendingXRayViews;
    if (pending == null) {
      throw StateError('Start X-Ray view selection before changing views.');
    }
    if (!pending.add(xRayView)) pending.remove(xRayView);
    notifyListeners();
  }

  void confirmXRayViewSelection() {
    final pending = _pendingXRayViews;
    if (pending == null || pending.isEmpty) {
      throw StateError('Select at least one X-Ray view before confirming.');
    }
    _selectedXRayViews = Set.of(XRayView.values.where(pending.contains));
    _lastConfirmedXRayViews = Set.of(_selectedXRayViews);
    _pendingXRayViews = null;
    _selectedTestIds.add(chestXRayTestId);
    _selectionVersion++;
    _removeAppliedCoupon();
    notifyListeners();
  }

  void cancelXRayViewSelection() {
    if (_pendingXRayViews == null) return;
    _pendingXRayViews = null;
    notifyListeners();
  }

  Future<void> _fetchPrice(String serviceId, String locationId) async {
    final groupId = _serviceGroupsById[serviceId];
    if (groupId == null) {
      _catalogueError = 'The selected test category is unavailable.';
      notifyListeners();
      return;
    }
    final locationPrices = _pricesByLocation.putIfAbsent(locationId, () => {});
    final cachedPrice = locationPrices[serviceId];
    if (cachedPrice != null) {
      _failedPriceIds.remove(serviceId);
      if (_selectedLocationId == locationId &&
          _servicePrices[serviceId] != cachedPrice) {
        _servicePrices[serviceId] = cachedPrice;
        notifyListeners();
      }
      return;
    }
    final key = _priceKey(locationId, serviceId);
    if (_loadingPriceKeys.contains(key)) return;
    _loadingPriceKeys.add(key);
    _failedPriceIds.remove(serviceId);
    notifyListeners();
    try {
      final price = await _catalogueApiService.getPrice(
        locationId: locationId,
        serviceId: serviceId,
        groupId: groupId,
      );
      if (_isDisposed) return;
      locationPrices[serviceId] = price;
      if (_selectedLocationId == locationId) {
        _servicePrices[serviceId] = price;
        if (_selectedTestIds.contains(serviceId)) {
          _selectionVersion++;
          _removeAppliedCoupon();
        }
      }
    } on Exception {
      if (!_isDisposed) {
        _failedPriceIds.add(serviceId);
      }
    } finally {
      if (!_isDisposed) {
        _loadingPriceKeys.remove(key);
        notifyListeners();
      }
    }
  }

  Future<void> loadSlots(DateTime date) async {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final today = DateTime.now();
    final firstAllowed = DateTime(today.year, today.month, today.day);
    if (dateOnly.isBefore(firstAllowed)) {
      throw ArgumentError.value(date, 'date', 'Past dates are not available.');
    }
    _selectedDate = dateOnly;
    _isLoadingSlots = true;
    _slotError = null;
    _pendingTimeSlot = null;
    notifyListeners();
    try {
      _timeSlots = await _catalogueApiService.getSlots(dateOnly);
      if (_selectedTimeSlotId != null &&
          !_timeSlots.any((slot) => slot.slotId == _selectedTimeSlotId)) {
        _selectedTimeSlotId = null;
        _selectedTimeSlot = '';
      }
    } on Exception {
      if (!_isDisposed) _slotError = 'Unable to load time slots.';
    } finally {
      if (!_isDisposed) {
        _isLoadingSlots = false;
        notifyListeners();
      }
    }
  }

  void beginTimeSlotSelection() {
    _pendingTimeSlot = null;
    notifyListeners();
  }

  void selectPendingTimeSlot(TimeSlot timeSlot) {
    if (!_timeSlots.any((slot) => slot.slotId == timeSlot.slotId)) return;
    if (_pendingTimeSlot?.slotId == timeSlot.slotId) return;
    _pendingTimeSlot = timeSlot;
    notifyListeners();
  }

  void confirmTimeSlotSelection() {
    final pendingTimeSlot = _pendingTimeSlot;
    if (pendingTimeSlot == null) {
      throw StateError('Select a time slot before confirming.');
    }
    _selectedTimeSlot = pendingTimeSlot.slotName;
    _selectedTimeSlotId = pendingTimeSlot.slotId;
    _pendingTimeSlot = null;
    notifyListeners();
  }

  void cancelTimeSlotSelection() {
    if (_pendingTimeSlot == null) return;
    _pendingTimeSlot = null;
    notifyListeners();
  }

  void toggleAddressSelection() {
    _selectedAddressId = isAddressSelected ? null : homeAddress?.id;
    notifyListeners();
  }

  bool selectAddress(String addressId) {
    if (!_savedAddresses.any((address) => address.id == addressId)) {
      return false;
    }
    _selectedAddressId = addressId;
    notifyListeners();
    return true;
  }

  static String createAddressId() => 'saved-address-${++_nextAddressId}';

  void addAddress(BookingAddress address) {
    if (_savedAddresses.any((savedAddress) => savedAddress.id == address.id)) {
      throw ArgumentError.value(
        address.id,
        'address.id',
        'Address already exists.',
      );
    }
    _savedAddresses.insert(0, address);
    _selectedAddressId = address.id;
    notifyListeners();
  }

  bool updateAddress(BookingAddress address) {
    final index = _savedAddresses.indexWhere(
      (savedAddress) => savedAddress.id == address.id,
    );
    if (index < 0) return false;
    _savedAddresses[index] = address;
    notifyListeners();
    return true;
  }

  bool deleteAddress(String addressId) {
    final index = _savedAddresses.indexWhere(
      (savedAddress) => savedAddress.id == addressId,
    );
    if (index < 0) return false;
    _savedAddresses.removeAt(index);
    if (_selectedAddressId == addressId) {
      _selectedAddressId = _savedAddresses.isEmpty
          ? null
          : _savedAddresses.first.id;
    }
    notifyListeners();
    return true;
  }

  void setPrescription(PrescriptionAttachment prescription) {
    _prescription = prescription;
    notifyListeners();
  }

  void removePrescription() {
    if (_prescription == null) return;
    _prescription = null;
    notifyListeners();
  }

  void selectPaymentMode(PaymentMode paymentMode) {
    if (_paymentMode == paymentMode) return;
    _paymentMode = paymentMode;
    notifyListeners();
  }

  void updateCouponCode(String value) {
    if (_isCouponCurrent || _couponCode == value) return;
    _appliedCoupon = null;
    _couponCode = value;
    notifyListeners();
  }

  Future<void> applyCoupon() async {
    final code = _couponCode.trim();
    if (code.isEmpty) {
      throw const CouponValidationException(CouponFailureReason.invalid);
    }
    if (_isValidatingCoupon) return;
    if (_appliedCoupon != null) {
      if (_isCouponCurrent &&
          _appliedCoupon!.code.toUpperCase() == code.toUpperCase()) {
        return;
      }
      _removeAppliedCoupon();
    }
    if (selectedTests.isEmpty || !areSelectedPricesLoaded) {
      throw const CouponValidationException(CouponFailureReason.notApplicable);
    }

    final requestVersion = _selectionVersion;
    final originalTotal = originalTotalPrice;
    _isValidatingCoupon = true;
    notifyListeners();
    try {
      final result = await _couponRepository.validateCoupon(
        CouponValidationRequest(
          code: code,
          subtotal: originalTotal,
          tests: selectedTests,
        ),
      );
      if (requestVersion != _selectionVersion ||
          originalTotal != originalTotalPrice) {
        throw const CouponValidationException(
          CouponFailureReason.bookingChanged,
        );
      }
      if (result.code.trim().toUpperCase() != code.toUpperCase() ||
          result.discountAmount <= 0 ||
          result.discountAmount > originalTotal ||
          !result.validUntil.isAfter(DateTime.now())) {
        throw const CouponValidationException(CouponFailureReason.server);
      }
      _appliedCoupon = result;
    } finally {
      _isValidatingCoupon = false;
      notifyListeners();
    }
  }

  void removeCoupon() {
    _appliedCoupon = null;
    _couponCode = '';
    notifyListeners();
  }

  BookingDetails createBookingDetails() {
    final validationError = validateContinue();
    if (validationError != null) {
      throw StateError(validationError);
    }
    return BookingDetails(
      patient: patient,
      tests: selectedTests,
      totalPrice: totalPrice,
      couponCode: _isCouponCurrent ? _appliedCoupon!.code : null,
      couponDiscount: couponDiscount,
      // TODO: the booking API has no visit-type field; keep this client-side.
      location: _selectedVisitLocation,
      locationId: _selectedLocationId!,
      timeSlot: _selectedTimeSlot,
      slotId: _selectedTimeSlotId!,
      date: _selectedDate,
      paymentMode: _paymentMode!,
      prescription: _prescription,
      address: selectedAddress,
    );
  }

  bool get _isCouponCurrent =>
      _appliedCoupon != null &&
      _appliedCoupon!.validUntil.isAfter(DateTime.now());

  void _removeAppliedCoupon() {
    if (_appliedCoupon == null) return;
    _appliedCoupon = null;
    _couponCode = '';
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
